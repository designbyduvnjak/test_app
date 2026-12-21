import 'package:raptor_ui/raptor_ui.dart';

import '../pages/foundations.dart';
import '../pages/screens.dart';
import 'catalog.dart';
import 'docs.dart';
import 'entries_actions.dart';
import 'entries_data.dart';
import 'entries_feedback_nav.dart';
import 'entries_forms.dart';

const _src = 'packages/raptor_ui/lib/src';

final foundationEntries = <HubEntry>[
  HubEntry(id: 'brand', name: 'Brand & logo', sourcePaths: const ['$_src/brand/raptor_logo.dart'], codeName: 'RaptorLogo', thumbnail: brandThumb, page: (_) => const BrandPage()),
  const HubEntry(id: 'surfaces', name: 'Surfaces & atmosphere', figma: false, status: HubStatus.planned),
  HubEntry(id: 'colors', name: 'Colour', sourcePaths: const ['$_src/tokens/colors.dart'], codeName: 'RaptorColors', thumbnail: colorsThumb, page: (_) => const ColorsPage()),
  HubEntry(id: 'type', name: 'Typography', sourcePaths: const ['$_src/tokens/typography.dart'], codeName: 'RaptorText', thumbnail: typeThumb, page: (_) => const TypePage()),
  HubEntry(id: 'spacing', name: 'Spacing & grid', sourcePaths: const ['$_src/tokens/layout.dart'], codeName: 'RaptorSpace', thumbnail: spacingThumb, page: (_) => const SpacingPage()),
  HubEntry(id: 'radius', name: 'Radius, sizing & elevation', sourcePaths: const ['$_src/tokens/layout.dart'], codeName: 'RaptorRadius', thumbnail: radiusThumb, page: (_) => const RadiusPage()),
  HubEntry(
    id: 'icons',
    name: 'Iconography',
    sourcePaths: const ['$_src/icons/raptor_icons.dart', '$_src/icons/category.dart', '$_src/components/category_tile.dart'],
    codeName: 'RaptorIcons',
    thumbnail: iconsThumb,
    page: (_) => const IconsPage(),
  ),
];

final patternEntries = <HubEntry>[
  HubEntry(id: 'home-screen', name: 'Home & Add expense', page: (_) => const ScreensPage()),
];

/// Sidebar structure, same as the HTML file.
const hubGroups = <HubGroup>[
  HubGroup('g-brand', 'Brand', HubSection.foundations, RaptorIcons.tag, ['brand', 'surfaces']),
  HubGroup('g-styles', 'Styles', HubSection.foundations, RaptorIcons.pen, ['colors', 'type', 'spacing', 'radius', 'icons']),
  HubGroup('g-btn', 'Buttons & menus', HubSection.components, RaptorIcons.plus, ['button', 'icon-button', 'fab', 'menu', 'arrow-button']),
  HubGroup('g-in', 'Inputs', HubSection.components, RaptorIcons.pen, ['text-field', 'amount', 'search', 'textarea']),
  HubGroup('g-sel', 'Selection', HubSection.components, RaptorIcons.checkCircle,
      ['select', 'category-picker', 'category-chip', 'segmented', 'date-picker', 'checkbox', 'radio', 'toggle']),
  HubGroup('g-entry', 'Receipts & split', HubSection.components, RaptorIcons.receipt, ['receipt-item', 'item-row', 'upload', 'split']),
  HubGroup('g-list', 'Lists & tables', HubSection.components, RaptorIcons.list, ['expense-row', 'tag', 'table']),
  HubGroup('g-card', 'Cards', HubSection.components, RaptorIcons.card, ['summary', 'bill-card', 'stats', 'budget']),
  HubGroup('g-data', 'Charts & people', HubSection.components, RaptorIcons.chart, ['chart', 'members', 'empty']),
  HubGroup('g-fb', 'Feedback', HubSection.components, RaptorIcons.bell, ['toast', 'totals-notice', 'alert', 'badge', 'tooltip', 'loading']),
  HubGroup('g-ov', 'Overlays', HubSection.components, RaptorIcons.copy, ['sheet', 'dialog']),
  HubGroup('g-nav', 'Navigation', HubSection.components, RaptorIcons.home, ['bottom-nav', 'top-bar', 'tabs', 'sidebar', 'stepper']),
  HubGroup('g-screens', 'Screens', HubSection.patterns, RaptorIcons.home, ['home-screen']),
];

/// Every page, in sidebar order.
final List<HubEntry> hubEntries = () {
  final all = {
    for (final e in [...foundationEntries, ...actionEntries, ...formEntries, ...dataEntries, ...feedbackEntries, ...navigationEntries, ...patternEntries]) e.id: e,
  };
  return [for (final g in hubGroups) for (final id in g.entryIds) all[id]!];
}();

HubEntry? entryById(String id) => hubEntries.where((e) => e.id == id).firstOrNull;

HubGroup groupOf(HubEntry e) => hubGroups.firstWhere((g) => g.entryIds.contains(e.id));

HubDocs docsFor(String id) => hubDocs[id] ?? const HubDocs();

/// Components only (not foundations or patterns), for the overview counts.
Iterable<HubEntry> get componentEntries => hubEntries.where((e) => groupOf(e).section == HubSection.components);
