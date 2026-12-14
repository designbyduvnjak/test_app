import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Colours of the hub itself (the documentation chrome), copied from the
/// HTML file's doc shell. Components inside use Raptor tokens.
abstract final class Hub {
  static const bg = Color(0xFFF4F6FA);
  static const stage = Color(0xFFFAFBFB);
  static const surface = Color(0xFFFFFFFF);
  static const s2 = Color(0xFFF7F9FC);
  static const s3 = Color(0xFFEEF2F7);
  static const line = Color(0xFFE8ECF2);
  static const line2 = Color(0xFFD6DDE7);
  static const cardLine = Color(0xFFE4E6EA);
  static const t1 = Color(0xFF0B0B0C);
  static const t2 = Color(0xFF3B4048);
  static const t3 = Color(0xFF5A6069);
  static const t4 = Color(0xFFA9AFB7);
  static const green = Color(0xFF14803C);
  static const red = Color(0xFFD1343A);
  static const amber = Color(0xFFA15C00);
  static const amberSoft = Color(0xFFFCF2E1);
  static const blue = Color(0xFF4A78C9);
  static const blueSoft = Color(0xFFF1F5FD);

  static const card = BoxDecoration(
    color: surface,
    borderRadius: BorderRadius.all(Radius.circular(20)),
    boxShadow: [BoxShadow(color: cardLine, spreadRadius: 1)],
  );

  static const title = TextStyle(fontFamily: 'Figtree', package: 'raptor_ui', fontWeight: FontWeight.w500, fontSize: 48, height: 52 / 48, letterSpacing: -0.96, color: t1);
  static const h2 = TextStyle(fontFamily: 'Figtree', package: 'raptor_ui', fontWeight: FontWeight.w500, fontSize: 24, height: 30 / 24, letterSpacing: -0.24, color: t1);
  static const lead = TextStyle(fontFamily: 'Figtree', package: 'raptor_ui', fontWeight: FontWeight.w400, fontSize: 16, height: 24 / 16, color: t2);
  static const body = TextStyle(fontFamily: 'Figtree', package: 'raptor_ui', fontWeight: FontWeight.w400, fontSize: 14, height: 21 / 14, color: t2);
  static const small = TextStyle(fontFamily: 'Figtree', package: 'raptor_ui', fontWeight: FontWeight.w400, fontSize: 12, height: 16 / 12, color: t3);
  static const label = TextStyle(fontFamily: 'Figtree', package: 'raptor_ui', fontWeight: FontWeight.w600, fontSize: 13, height: 18 / 13, color: t1);
  static const overline = TextStyle(fontFamily: 'Figtree', package: 'raptor_ui', fontWeight: FontWeight.w600, fontSize: 11, height: 13 / 11, letterSpacing: .66, color: t4);
  static const mono = TextStyle(fontFamily: 'monospace', fontSize: 12, height: 16 / 12, color: t2);
}

Future<void> openUrl(String url) => launchUrl(Uri.parse(url), webOnlyWindowName: '_blank');

class HubSectionTitle extends StatelessWidget {
  const HubSectionTitle(this.title, {super.key, this.description});
  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 44, bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(header: true, child: Text(title, style: Hub.h2)),
        if (description != null) ...[
          const SizedBox(height: 6),
          ConstrainedBox(constraints: const BoxConstraints(maxWidth: 720), child: Text(description!, style: Hub.body.copyWith(color: Hub.t3))),
        ],
      ]),
    );
  }
}

/// A card with a grey stage on top and a label underneath, like the HTML
/// state grid.
class HubStage extends StatelessWidget {
  const HubStage({super.key, required this.label, required this.child, this.note, this.width, this.background, this.minHeight = 180});
  final String label;
  final String? note;
  final Widget child;
  final double? width;
  final Color? background;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: Hub.card,
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Container(
          constraints: BoxConstraints(minHeight: minHeight),
          color: background ?? Hub.stage,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
          alignment: Alignment.center,
          child: child,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: Hub.label),
            if (note != null) Padding(padding: const EdgeInsets.only(top: 2), child: Text(note!, style: Hub.small)),
          ]),
        ),
      ]),
    );
  }
}

/// Small pill: Figma, Extended, Planned…
class HubTag extends StatelessWidget {
  const HubTag(this.label, {super.key, this.muted = false, this.color, this.background});
  final String label;
  final bool muted;
  final Color? color, background;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 7),
      decoration: BoxDecoration(
        color: background ?? (muted ? RaptorColors.bgSubtle : Hub.blueSoft),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Center(
        widthFactor: 1,
        child: Text(label, style: RaptorText.caption2Bold.copyWith(color: color ?? (muted ? RaptorColors.textSecondary : Hub.blue))),
      ),
    );
  }
}

class HubBullets extends StatelessWidget {
  const HubBullets(this.items, {super.key, this.marker = '•', this.markerColor});
  final List<String> items;
  final String marker;
  final Color? markerColor;

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (final i in items)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(width: 18, child: Text(marker, style: Hub.body.copyWith(color: markerColor ?? Hub.t3))),
            Expanded(child: SelectableText(i, style: Hub.body)),
          ]),
        ),
    ]);
  }
}

class HubCard extends StatelessWidget {
  const HubCard({super.key, required this.child, this.padding = const EdgeInsets.fromLTRB(22, 18, 22, 18)});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(width: double.infinity, decoration: Hub.card, padding: padding, child: child);
}

/// Table with a grey header row, like `.spec-t` in the HTML.
class HubTable extends StatelessWidget {
  const HubTable({super.key, required this.headers, required this.rows, this.widths = const {}});
  final List<String> headers;
  final List<List<String>> rows;
  final Map<int, TableColumnWidth> widths;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: Hub.card,
      clipBehavior: Clip.antiAlias,
      child: Table(
        columnWidths: widths,
        defaultVerticalAlignment: TableCellVerticalAlignment.top,
        border: const TableBorder(horizontalInside: BorderSide(color: Hub.line)),
        children: [
          TableRow(
            decoration: const BoxDecoration(color: Hub.s2),
            children: [for (final h in headers) _cell(Text(h, style: Hub.small.copyWith(fontWeight: FontWeight.w600)))],
          ),
          for (final r in rows)
            TableRow(children: [
              for (var i = 0; i < r.length; i++) _cell(SelectableText(r[i], style: i == 0 ? Hub.label.copyWith(fontWeight: FontWeight.w500) : Hub.body.copyWith(fontSize: 13))),
            ]),
        ],
      ),
    );
  }

  Widget _cell(Widget w) => Padding(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13), child: w);
}

class DoDont extends StatelessWidget {
  const DoDont({super.key, required this.dos, required this.donts, this.doTitle = 'Do', this.dontTitle = 'Don’t'});
  final List<String> dos, donts;
  final String doTitle, dontTitle;

  @override
  Widget build(BuildContext context) {
    Widget col(String title, List<String> items, Color c, RaptorIconData icon) => Expanded(
          child: Container(
            decoration: Hub.card,
            clipBehavior: Clip.antiAlias,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c, width: 3))),
                child: Row(children: [
                  RaptorIcon(icon, size: 16, color: c),
                  const SizedBox(width: 8),
                  Text(title, style: Hub.label.copyWith(color: c, fontSize: 14)),
                ]),
              ),
              Padding(padding: const EdgeInsets.fromLTRB(18, 12, 18, 16), child: HubBullets(items)),
            ]),
          ),
        );
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        col(doTitle, dos, Hub.green, RaptorIcons.checkCircle),
        const SizedBox(width: 14),
        col(dontTitle, donts, Hub.red, RaptorIcons.xCircle),
      ]),
    );
  }
}

/// Text link that opens in a new tab.
class HubLink extends StatelessWidget {
  const HubLink(this.label, {super.key, required this.url, this.style, this.icon});
  final String label;
  final String? url;
  final TextStyle? style;
  final RaptorIconData? icon;

  @override
  Widget build(BuildContext context) {
    final s = style ?? Hub.body.copyWith(color: Hub.blue, fontWeight: FontWeight.w600);
    if (url == null) return Text(label, style: s.copyWith(color: Hub.t2));
    return RaptorPressable(
      onTap: () => openUrl(url!),
      semanticLabel: label,
      builder: (context, states) => Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[RaptorIcon(icon!, size: 14, color: s.color), const SizedBox(width: 4)],
        Text(label, style: s.copyWith(decoration: states.contains(WidgetState.hovered) ? TextDecoration.underline : null, decorationColor: s.color)),
      ]),
    );
  }
}
