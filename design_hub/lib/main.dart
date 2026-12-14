import 'package:material_ui/material_ui.dart';
import 'package:raptor_ui/raptor_ui.dart';

import 'catalog/registry.dart';
import 'history/history.dart';
import 'pages/changelog_page.dart';
import 'pages/component_page.dart';
import 'pages/overview_page.dart';
import 'shell/sidebar.dart';
import 'shell/widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  HubHistory.instance = await HubHistory.load();
  runApp(const DesignHub());
}

class DesignHub extends StatelessWidget {
  const DesignHub({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Raptor design hub',
      debugShowCheckedModeBanner: false,
      theme: RaptorTheme.light().copyWith(scaffoldBackgroundColor: Hub.bg),
      initialRoute: '/overview',
      onGenerateRoute: (settings) {
        var id = (settings.name ?? '/').replaceFirst('/', '');
        if (id.isEmpty || (id != 'changelog' && id != 'overview' && entryById(id) == null)) id = 'overview';
        return PageRouteBuilder<void>(
          settings: RouteSettings(name: '/$id'),
          pageBuilder: (context, _, _) => HubShell(current: id),
          transitionDuration: Duration.zero,
          reverseTransitionDuration: Duration.zero,
        );
      },
    );
  }
}

/// Sidebar + scrolling page.
class HubShell extends StatelessWidget {
  const HubShell({super.key, required this.current});
  final String current;

  @override
  Widget build(BuildContext context) {
    final page = switch (current) {
      'overview' => const OverviewPage(),
      'changelog' => const ChangelogPage(),
      _ => ComponentPage(key: ValueKey(current), entry: entryById(current)!),
    };
    return CallbackShortcuts(
      bindings: {
        const CharacterActivator('/'): () => SidebarState.instance.filterFocus.requestFocus(),
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            HubSidebar(current: current, onOpen: (id) => Navigator.of(context).pushNamed('/$id')),
            Expanded(
              child: SelectionArea(
                child: SingleChildScrollView(
                  key: PageStorageKey(current),
                  padding: const EdgeInsets.fromLTRB(48, 34, 48, 120),
                  child: Center(
                    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1180), child: page),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
