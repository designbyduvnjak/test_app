import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import '../catalog/catalog.dart';
import '../catalog/registry.dart';
import 'widgets.dart';

/// Sidebar state that survives page changes: open groups and the filter.
class SidebarState extends ChangeNotifier {
  static final instance = SidebarState();

  final openGroups = <String>{};
  final filter = TextEditingController();
  final filterFocus = FocusNode();

  void toggle(String group) {
    openGroups.contains(group) ? openGroups.remove(group) : openGroups.add(group);
    notifyListeners();
  }

  void reveal(String id) {
    for (final g in hubGroups) {
      if (g.entryIds.contains(id) && g.entryIds.length > 1) openGroups.add(g.id);
    }
  }
}

/// 292 px sidebar with groups and a filter, same structure as the HTML.
class HubSidebar extends StatefulWidget {
  const HubSidebar({super.key, required this.current, required this.onOpen});

  /// Current page id ('overview', 'changelog' or an entry id).
  final String current;
  final ValueChanged<String> onOpen;

  @override
  State<HubSidebar> createState() => _HubSidebarState();
}

class _HubSidebarState extends State<HubSidebar> {
  final SidebarState s = SidebarState.instance;

  @override
  void initState() {
    super.initState();
    s.reveal(widget.current);
    s.addListener(_rebuild);
    s.filter.addListener(_rebuild);
  }

  @override
  void dispose() {
    s.removeListener(_rebuild);
    s.filter.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() => setState(() {});

  bool _hit(HubEntry e, String q) {
    if (q.isEmpty) return true;
    final hay = '${e.name} ${e.id} ${e.codeName ?? ''} ${docsFor(e.id).desc} ${groupOf(e).label}'.toLowerCase();
    return hay.contains(q);
  }

  @override
  Widget build(BuildContext context) {
    final q = s.filter.text.trim().toLowerCase();
    final children = <Widget>[
      _single('overview', 'Overview', RaptorIcons.home),
      _single('changelog', 'Changelog', RaptorIcons.commit),
    ];
    HubSection? section;
    var any = false;
    for (final g in hubGroups) {
      final entries = [for (final id in g.entryIds) entryById(id)!].where((e) => _hit(e, q) || g.label.toLowerCase().contains(q)).toList();
      if (entries.isEmpty) continue;
      any = true;
      if (g.section != section) {
        section = g.section;
        children.add(Padding(padding: const EdgeInsets.fromLTRB(12, 20, 12, 8), child: Text(g.section.label.toUpperCase(), style: Hub.overline)));
      }
      if (g.entryIds.length == 1) {
        children.add(_single(entries.first.id, entries.first.name, g.icon));
        continue;
      }
      final open = q.isNotEmpty || s.openGroups.contains(g.id);
      final has = g.entryIds.contains(widget.current);
      children.add(_groupRow(g, open, has));
      if (open) {
        children.add(Padding(
          padding: const EdgeInsets.only(left: 20, top: 4, bottom: 8),
          child: DecoratedBox(
            decoration: const BoxDecoration(border: Border(left: BorderSide(color: Hub.line2))),
            child: Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Column(children: [for (final e in entries) _kid(e)]),
            ),
          ),
        ));
      }
    }
    if (!any && q.isNotEmpty) {
      children.add(Padding(padding: const EdgeInsets.all(12), child: Text('No components match “${s.filter.text}”.', style: Hub.small)));
    }

    return Container(
      width: 292,
      decoration: const BoxDecoration(color: Hub.surface, border: Border(right: BorderSide(color: Hub.line))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
          child: Row(children: [
            const RaptorLogo(height: 26),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(color: Hub.s3, borderRadius: BorderRadius.circular(99)),
              child: Text('Design hub', style: Hub.small.copyWith(fontWeight: FontWeight.w500)),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 18, 14, 4),
          child: CallbackShortcuts(
            bindings: {const SingleActivator(LogicalKeyboardKey.escape): s.filter.clear},
            child: RaptorSearchBar(controller: s.filter, focusNode: s.filterFocus, placeholder: 'Filter  ( / )', onFilterTap: null),
          ),
        ),
        Expanded(
          child: ListView(padding: const EdgeInsets.fromLTRB(14, 0, 14, 24), children: children),
        ),
      ]),
    );
  }

  Widget _single(String id, String label, RaptorIconData icon) {
    final on = widget.current == id;
    return _row(
      onTap: () => widget.onOpen(id),
      selected: on,
      child: Row(children: [
        RaptorIcon(icon, size: 18, color: on ? Hub.t1 : Hub.t3),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: _navStyle(on, Hub.t2))),
      ]),
      height: 40,
      radius: 12,
    );
  }

  Widget _groupRow(HubGroup g, bool open, bool has) {
    return _row(
      onTap: () => s.toggle(g.id),
      selected: open,
      child: Row(children: [
        RaptorIcon(g.icon, size: 18, color: open || has ? Hub.t1 : Hub.t3),
        const SizedBox(width: 12),
        Expanded(child: Text(g.label, style: _navStyle(open, has ? Hub.t1 : Hub.t2))),
        RaptorIcon(open ? RaptorIcons.chevronUp : RaptorIcons.chevronDown, size: 16, color: Hub.t3),
      ]),
      height: 40,
      radius: 12,
    );
  }

  Widget _kid(HubEntry e) {
    final on = widget.current == e.id;
    return _row(
      onTap: () => widget.onOpen(e.id),
      selected: on,
      height: 36,
      radius: 10,
      padding: const EdgeInsets.only(left: 14, right: 10),
      child: Row(children: [
        Expanded(
          child: Text(
            e.name,
            overflow: TextOverflow.ellipsis,
            style: _navStyle(on, e.inCode ? Hub.t3 : Hub.t4),
          ),
        ),
        if (!e.inCode)
          const HubTag('Planned', muted: true)
        else if (e.figma)
          const HubTag('Figma'),
      ]),
    );
  }

  TextStyle _navStyle(bool on, Color off) => TextStyle(
        fontFamily: 'Figtree',
        package: 'raptor_ui',
        fontSize: 14,
        fontWeight: on ? FontWeight.w600 : FontWeight.w500,
        color: on ? Hub.t1 : off,
      );

  Widget _row({required VoidCallback onTap, required bool selected, required Widget child, required double height, required double radius, EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 12)}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: RaptorPressable(
        onTap: onTap,
        selected: selected,
        builder: (context, states) => Container(
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            color: selected ? Hub.s3 : (states.contains(WidgetState.hovered) ? Hub.s2 : null),
            borderRadius: BorderRadius.circular(radius),
            boxShadow: states.contains(WidgetState.focused) ? RaptorElevation.focusRing : null,
          ),
          child: child,
        ),
      ),
    );
  }
}
