import 'package:flutter/material.dart';

import '../data/demo_store.dart';
import '../theme/app_theme.dart';
import '../widgets/dashboard_panels.dart';
import '../widgets/dispatch_map.dart';

const _navItems = <_NavItem>[
  _NavItem('Overview', Icons.grid_view_rounded),
  _NavItem('Orders', Icons.receipt_long_rounded, badge: '8'),
  _NavItem('Menu', Icons.restaurant_menu_rounded),
  _NavItem('Customers', Icons.group_outlined),
  _NavItem('Reports', Icons.insights_rounded),
  _NavItem('Dispatch', Icons.map_outlined),
];

class _NavItem {
  const _NavItem(this.label, this.icon, {this.badge});
  final String label;
  final IconData icon;
  final String? badge;
}

String _displayName(String email) {
  final first = email.split('@').first.split(RegExp(r'[._-]')).first;
  if (first.isEmpty) return 'Amina';
  return '${first[0].toUpperCase()}${first.substring(1)}';
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.userEmail = 'amina@altra.co.tz', this.onSignOut});
  final String userEmail;
  final VoidCallback? onSignOut;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  int _selected = 0;
  String _range = 'Today';
  late final AnimationController _pageController = AnimationController(vsync: this, duration: const Duration(milliseconds: 260), value: 1);
  late final Animation<double> _pageFade = CurvedAnimation(parent: _pageController, curve: Curves.easeOutCubic);
  late final Animation<Offset> _pageSlide = Tween<Offset>(begin: const Offset(0, .015), end: Offset.zero).animate(_pageFade);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final desktop = constraints.maxWidth >= 1100;
      final compact = constraints.maxWidth < 720;
      return Scaffold(
        body: SafeArea(
          bottom: !compact,
          child: Row(
            children: [
              if (desktop) _Sidebar(selected: _selected, userEmail: widget.userEmail, onSelect: _select, onSignOut: widget.onSignOut),
              Expanded(
                child: Column(
                  children: [
                    _TopBar(compact: compact, userEmail: widget.userEmail, onSignOut: widget.onSignOut, onSearch: () => _showSearch(context, _select)),
                    Expanded(
                      child: FadeTransition(
                        opacity: _pageFade,
                        child: SlideTransition(
                          position: _pageSlide,
                          child: IndexedStack(index: _selected, children: _buildPages(compact)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: compact ? _MobileNav(selected: _selected, onSelect: _select) : null,
      );
    });
  }

  void _select(int index) {
    if (index == _selected) return;
    setState(() => _selected = index);
    _pageController.forward(from: 0);
  }

  List<Widget> _buildPages(bool compact) => [
    _OverviewPage(compact: compact, ownerName: _displayName(widget.userEmail), range: _range, onRangeChanged: (value) => setState(() => _range = value), onOrders: () => _select(1)),
    const _SectionPage(title: 'Orders', eyebrow: 'SERVICE FLOOR', subtitle: 'Every order, in one calm place.', child: OrdersPanel(fullPage: true)),
    const _SectionPage(title: 'Menu studio', eyebrow: 'YOUR LINEUP', subtitle: 'Keep the favourites fresh and the margins healthy.', child: MenuPanel()),
    const _SectionPage(title: 'People first', eyebrow: 'YOUR COMMUNITY', subtitle: 'A little care turns first orders into regulars.', child: CustomersPanel()),
    _SectionPage(title: 'Reports & analytics', eyebrow: 'THE BIG PICTURE', subtitle: 'Clear performance reports for a fast-moving Dar es Salaam service floor.', child: AnalyticsPanel(range: _range, onRangeChanged: (value) => setState(() => _range = value))),
    _SectionPage(title: 'Dispatch map', eyebrow: 'SERVICE AREA · DAR ES SALAAM', subtitle: 'Mapped neighbourhoods, an operational sample queue and clearly labelled rider records.', child: _LazyDispatchPanel(active: _selected == 5)),
  ];
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.compact, required this.userEmail, required this.onSearch, this.onSignOut});
  final bool compact;
  final String userEmail;
  final VoidCallback onSearch;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 76,
      padding: EdgeInsets.symmetric(horizontal: compact ? 18 : 34),
      decoration: const BoxDecoration(color: AltraColors.cream, border: Border(bottom: BorderSide(color: AltraColors.line, width: .7))),
      child: Row(
        children: [
          if (compact) ...[
            Container(width: 34, height: 34, decoration: BoxDecoration(color: AltraColors.orange, borderRadius: BorderRadius.circular(11)), child: const Center(child: Text('A', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 20)))),
            const SizedBox(width: 10),
            const Text('altra', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -1.2)),
          ] else ...[
            _Breadcrumb(selected: _navItems[_selectedIndexFromContext(context)]),
          ],
          const Spacer(),
          _TopAction(icon: Icons.search_rounded, onTap: onSearch),
          const SizedBox(width: 8),
          _TopAction(icon: Icons.notifications_none_rounded, dot: true, onTap: () => _showToast(context, 'You’re all caught up.')),
          const SizedBox(width: 14),
          Container(height: 34, width: 1, color: AltraColors.line),
          const SizedBox(width: 14),
          _ProfileChip(compact: true, userEmail: userEmail, onTap: () => _showSettings(context, userEmail: userEmail, onSignOut: onSignOut)),
        ],
      ),
    );
  }

  int _selectedIndexFromContext(BuildContext context) {
    final state = context.findAncestorStateOfType<_DashboardScreenState>();
    return state?._selected ?? 0;
  }
}

class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({required this.selected});
  final _NavItem selected;

  @override
  Widget build(BuildContext context) => Row(children: [
    const Text('Altra studio', style: TextStyle(color: AltraColors.muted, fontSize: 12, fontWeight: FontWeight.w500)),
    const Padding(padding: EdgeInsets.symmetric(horizontal: 11), child: Icon(Icons.chevron_right_rounded, size: 16, color: Color(0xFFB5B1AA))),
    Text(selected.label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
  ]);
}

class _TopAction extends StatelessWidget {
  const _TopAction({required this.icon, required this.onTap, this.dot = false});
  final IconData icon;
  final VoidCallback onTap;
  final bool dot;

  @override
  Widget build(BuildContext context) => IconButton(
    visualDensity: VisualDensity.compact,
    onPressed: onTap,
    icon: Stack(clipBehavior: Clip.none, children: [
      Icon(icon, size: 20, color: AltraColors.ink),
      if (dot) Positioned(right: -1, top: -1, child: Container(width: 7, height: 7, decoration: BoxDecoration(color: AltraColors.orange, shape: BoxShape.circle, border: Border.all(color: AltraColors.cream, width: 1.5)))),
    ]),
  );
}

class _ProfileChip extends StatelessWidget {
  const _ProfileChip({this.compact = false, this.onTap, this.userEmail = 'amina@altra.co.tz'});
  final bool compact;
  final VoidCallback? onTap;
  final String userEmail;

  @override
  Widget build(BuildContext context) {
    final initials = userEmail.split('@').first.split(RegExp(r'[._-]')).where((part) => part.isNotEmpty).take(2).map((part) => part[0].toUpperCase()).join();
    return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(13),
    child: Padding(padding: const EdgeInsets.all(3), child: Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 34, height: 34, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFFFAA70), Color(0xFFFF5C00)]), borderRadius: BorderRadius.circular(12)), child: Center(child: Text(initials.isEmpty ? 'A' : initials, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)))),

      if (!compact) ...[const SizedBox(width: 10), Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(userEmail.split('@').first, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)), const SizedBox(height: 2), const Text('Demo owner', style: TextStyle(fontSize: 10, color: AltraColors.muted))]), const SizedBox(width: 6), const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AltraColors.muted)],
    ])),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.selected, required this.userEmail, required this.onSelect, this.onSignOut});
  final int selected;
  final String userEmail;
  final ValueChanged<int> onSelect;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 238,
      padding: const EdgeInsets.fromLTRB(18, 25, 14, 18),
      decoration: const BoxDecoration(color: AltraColors.paper, border: Border(right: BorderSide(color: AltraColors.line, width: .8))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(padding: const EdgeInsets.only(left: 8, bottom: 34), child: Row(children: [
          Container(width: 38, height: 38, decoration: BoxDecoration(color: AltraColors.orange, borderRadius: BorderRadius.circular(13), boxShadow: [BoxShadow(color: AltraColors.orange.withOpacity(.18), blurRadius: 14, offset: const Offset(0, 5))]), child: const Center(child: Text('A', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)))),
          const SizedBox(width: 11), const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('altra', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -1.3, height: 1)), SizedBox(height: 4), Text('RESTAURANT STUDIO', style: TextStyle(fontSize: 8, color: AltraColors.muted, letterSpacing: 1.4, fontWeight: FontWeight.w700))]),
        ])),
        const _NavLabel('WORKSPACE'),
        const SizedBox(height: 10),
        ...List.generate(_navItems.length, (index) => _SidebarItem(item: _navItems[index], active: selected == index, onTap: () => onSelect(index))),
        const SizedBox(height: 27),
        const _NavLabel('YOUR BUSINESS'),
        const SizedBox(height: 10),
        _SidebarItem(item: const _NavItem('Promotions', Icons.local_activity_outlined), active: false, onTap: () => _showToast(context, 'Promotions workspace is coming soon.')),
        _SidebarItem(item: const _NavItem('Settings', Icons.settings_outlined), active: false, onTap: () => _showSettings(context, userEmail: userEmail, onSignOut: onSignOut)),
        const Spacer(),
        _SidePromo(onTap: () => _showToast(context, 'Your weekly report is being prepared.')),
        const SizedBox(height: 14),
        Padding(padding: const EdgeInsets.only(left: 10), child: Row(children: [Container(width: 7, height: 7, decoration: const BoxDecoration(color: AltraColors.green, shape: BoxShape.circle)), const SizedBox(width: 8), const Text('All systems delicious', style: TextStyle(color: AltraColors.muted, fontSize: 10, fontWeight: FontWeight.w600))])),
      ]),
    );
  }
}

class _NavLabel extends StatelessWidget {
  const _NavLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(left: 12), child: Text(text, style: const TextStyle(color: Color(0xFFAAA69F), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.4)));
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({required this.item, required this.active, required this.onTap});
  final _NavItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Material(color: active ? AltraColors.paleOrange : Colors.transparent, borderRadius: BorderRadius.circular(13), child: InkWell(borderRadius: BorderRadius.circular(13), onTap: onTap, child: SizedBox(height: 43, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [
    Icon(item.icon, size: 18, color: active ? AltraColors.orange : AltraColors.muted),
    const SizedBox(width: 12), Expanded(child: Text(item.label, style: TextStyle(color: active ? AltraColors.ink : const Color(0xFF68665F), fontSize: 12, fontWeight: active ? FontWeight.w700 : FontWeight.w500))),
    if (item.badge != null) Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: active ? Colors.white : const Color(0xFFF3F0EA), borderRadius: BorderRadius.circular(8)), child: Text(item.badge!, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AltraColors.orange))),
  ]))))));
}

class _SidePromo extends StatelessWidget {
  const _SidePromo({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(color: const Color(0xFF24211E), borderRadius: BorderRadius.circular(18), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(18), child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [const Icon(Icons.auto_awesome_rounded, color: Color(0xFFFFB07A), size: 16), const Spacer(), Container(width: 5, height: 5, decoration: const BoxDecoration(color: Color(0xFFFFB07A), shape: BoxShape.circle))]),
    const SizedBox(height: 12), const Text('A little insight goes a long way.', style: TextStyle(color: Colors.white, fontSize: 13, height: 1.35, fontWeight: FontWeight.w700)),
    const SizedBox(height: 7), Text('Your weekly flavour report is ready.', style: TextStyle(color: Colors.white.withOpacity(.58), fontSize: 10, height: 1.4)),
    const SizedBox(height: 13), const Row(children: [Text('View report', style: TextStyle(color: Color(0xFFFFB07A), fontSize: 10, fontWeight: FontWeight.w700)), SizedBox(width: 5), Icon(Icons.arrow_forward_rounded, color: Color(0xFFFFB07A), size: 13)]),
  ]))));
}

class _MobileNav extends StatelessWidget {
  const _MobileNav({required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: selected,
    onDestinationSelected: onSelect,
    height: 66,
    backgroundColor: Colors.white,
    indicatorColor: AltraColors.paleOrange,
    labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
    destinations: _navItems.take(6).map((item) => NavigationDestination(icon: Icon(item.icon), selectedIcon: Icon(item.icon, color: AltraColors.orange), label: item.label)).toList(),
  );
}

class _LazyDispatchPanel extends StatefulWidget {
  const _LazyDispatchPanel({required this.active});
  final bool active;

  @override
  State<_LazyDispatchPanel> createState() => _LazyDispatchPanelState();
}

class _LazyDispatchPanelState extends State<_LazyDispatchPanel> {
  late bool _hasOpened = widget.active;

  @override
  void didUpdateWidget(covariant _LazyDispatchPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active) _hasOpened = true;
  }

  @override
  Widget build(BuildContext context) => _hasOpened ? const DispatchMapPanel() : const SizedBox.shrink();
}

class _OverviewPage extends StatelessWidget {
  const _OverviewPage({required this.compact, required this.ownerName, required this.range, required this.onRangeChanged, required this.onOrders});
  final bool compact;
  final String ownerName;
  final String range;
  final ValueChanged<String> onRangeChanged;
  final VoidCallback onOrders;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 760;
    return SingleChildScrollView(padding: EdgeInsets.fromLTRB(compact ? 18 : 34, 26, compact ? 18 : 34, 38), child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1480), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _PageHeading(title: 'Good evening, $ownerName', subtitle: 'Here’s what’s cooking at Altra today.', right: _RangePicker(value: range, onChanged: onRangeChanged)),
      const SizedBox(height: 23),
      const WelcomeBanner(),
      const SizedBox(height: 20),
      const MetricsGrid(),
      const SizedBox(height: 20),
      if (narrow) ...[
        SalesChart(range: range, onRangeChanged: onRangeChanged),
        const SizedBox(height: 18),
        const TodayPulsePanel(),
      ] else Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(flex: 7, child: SalesChart(range: range, onRangeChanged: onRangeChanged)),
        const SizedBox(width: 18),
        const Expanded(flex: 4, child: TodayPulsePanel()),
      ]),
      const SizedBox(height: 20),
      OrdersPanel(onViewAll: onOrders, editable: false),
      const SizedBox(height: 20),
      if (narrow) const MenuPanel(editable: false) else Row(crossAxisAlignment: CrossAxisAlignment.start, children: const [Expanded(child: MenuPanel(editable: false)), SizedBox(width: 18), Expanded(child: InsightCard())]),
      if (narrow) ...[const SizedBox(height: 18), const InsightCard()],
      const SizedBox(height: 36),
      const _WorkspaceFooter(),
    ]))));
  }
}

class _SectionPage extends StatelessWidget {
  const _SectionPage({required this.title, required this.eyebrow, required this.subtitle, required this.child});
  final String title;
  final String eyebrow;
  final String subtitle;
  final Widget child;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(padding: const EdgeInsets.fromLTRB(30, 28, 30, 42), child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1480), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(eyebrow, style: const TextStyle(fontSize: 9, color: AltraColors.orange, fontWeight: FontWeight.w800, letterSpacing: 1.8)),
    const SizedBox(height: 8), Text(title, style: Theme.of(context).textTheme.headlineLarge), const SizedBox(height: 5), Text(subtitle, style: Theme.of(context).textTheme.bodyMedium), const SizedBox(height: 24), child,
    const SizedBox(height: 36),
    const _WorkspaceFooter(),
  ]))));
}

class _WorkspaceFooter extends StatelessWidget {
  const _WorkspaceFooter();

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.only(top: 18),
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: AltraColors.line))),
        child: LayoutBuilder(builder: (context, constraints) {
          final compact = constraints.maxWidth < 520;
          final brand = Row(mainAxisSize: MainAxisSize.min, children: [
            Container(width: 30, height: 30, decoration: BoxDecoration(color: AltraColors.ink, borderRadius: BorderRadius.circular(9)), child: const Center(child: Text('A', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w900)))),
            const SizedBox(width: 9),
            const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('ALTRA STUDIO', style: TextStyle(fontSize: 9, color: AltraColors.ink, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
              SizedBox(height: 3),
              Text('Restaurant operations', style: TextStyle(fontSize: 8, color: AltraColors.muted)),
            ]),
          ]);
          final demo = Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(color: const Color(0xFFF1F2EF), borderRadius: BorderRadius.circular(6), border: Border.all(color: AltraColors.line)),
            child: const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.info_outline_rounded, size: 11, color: AltraColors.muted),
              SizedBox(width: 5),
              Text('DEMO ENVIRONMENT', style: TextStyle(fontSize: 7, color: AltraColors.muted, fontWeight: FontWeight.w800, letterSpacing: .7)),
            ]),
          );
          if (compact) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            brand,
            const SizedBox(height: 12),
            demo,
            const SizedBox(height: 8),
            const Text('Sample data only · Not connected to live orders, payments or GPS.', style: TextStyle(fontSize: 8, height: 1.45, color: AltraColors.muted)),
            const SizedBox(height: 6),
            const Text('Dar es Salaam, Tanzania', style: TextStyle(fontSize: 8, color: AltraColors.muted)),
          ]);
          return Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            brand,
            const Spacer(),
            const Flexible(child: Text('Sample data only · Not connected to live orders, payments or GPS.', textAlign: TextAlign.right, style: TextStyle(fontSize: 8, height: 1.45, color: AltraColors.muted))),
            const SizedBox(width: 14),
            demo,
          ]);
        }),
      );
}

class _PageHeading extends StatelessWidget {
  const _PageHeading({required this.title, required this.subtitle, required this.right});
  final String title;
  final String subtitle;
  final Widget right;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final narrow = constraints.maxWidth < 630;
    final titleBlock = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('TUESDAY, 24 NOVEMBER 2026', style: const TextStyle(fontSize: 9, letterSpacing: 1.4, color: AltraColors.muted, fontWeight: FontWeight.w700)), const SizedBox(height: 7), Text(title, style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: narrow ? 27 : 31)), const SizedBox(height: 4), Text(subtitle, style: Theme.of(context).textTheme.bodyMedium)]);
    if (narrow) return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [titleBlock, const SizedBox(height: 13), right]);
    return Row(children: [Expanded(child: titleBlock), right]);
  });
}

class _RangePicker extends StatelessWidget {
  const _RangePicker({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(13), border: Border.all(color: AltraColors.line)), child: Row(mainAxisSize: MainAxisSize.min, children: ['Today', 'Week', 'Month'].map((item) => InkWell(borderRadius: BorderRadius.circular(9), onTap: () => onChanged(item), child: AnimatedContainer(duration: const Duration(milliseconds: 180), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: value == item ? AltraColors.ink : Colors.transparent, borderRadius: BorderRadius.circular(9)), child: Text(item, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: value == item ? Colors.white : AltraColors.muted))))).toList()));
}

Future<void> _persistSetting(String key, bool value) async {
  try {
    await DemoStore.saveSetting(key, value);
  } catch (_) {
    // UI preferences remain usable if the platform cannot persist them.
  }
}

void _showToast(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), behavior: SnackBarBehavior.floating, width: 360, duration: const Duration(seconds: 2)));

void _showSearch(BuildContext context, ValueChanged<int> onNavigate) {
  showSearch<_SearchHit?>(context: context, delegate: _AltraSearchDelegate(onNavigate));
}

class _SearchHit {
  const _SearchHit(this.title, this.detail, this.icon, this.destination);
  final String title, detail;
  final IconData icon;
  final int destination;
}

class _AltraSearchDelegate extends SearchDelegate<_SearchHit?> {
  _AltraSearchDelegate(this.onNavigate);
  final ValueChanged<int> onNavigate;

  static const _index = <_SearchHit>[
    _SearchHit('Mishkaki platter', 'Menu · house pili pili · TZS 28,000', Icons.kebab_dining_rounded, 2),
    _SearchHit('Chipsi kuku', 'Menu · crispy favourite · TZS 19,500', Icons.lunch_dining_rounded, 2),
    _SearchHit('Zanzibar pilau', 'Menu · coastal masala · TZS 22,000', Icons.rice_bowl_rounded, 2),
    _SearchHit('Urojo special', 'Menu · Zanzibar mix · TZS 18,000', Icons.soup_kitchen_rounded, 2),
    _SearchHit('Samaki wa kupaka', 'Menu · coconut sauce · TZS 32,000', Icons.set_meal_rounded, 2),
    _SearchHit('Viazi karai + chai', 'Menu · Dar street-food favourite · TZS 16,000', Icons.breakfast_dining_rounded, 2),
    _SearchHit('Chapati mayai', 'Menu · layered chapati · TZS 14,000', Icons.bakery_dining_rounded, 2),
    _SearchHit('Order AL-2841', 'Neema M. · Masaki · Preparing', Icons.receipt_long_rounded, 1),
    _SearchHit('Order AL-2840', 'Baraka J. · Oyster Bay · On the way', Icons.receipt_long_rounded, 1),
    _SearchHit('Neema M.', 'Guest · Oyster Bay · 12 visits', Icons.person_outline_rounded, 3),
    _SearchHit('Baraka J.', 'Guest · Masaki · 9 visits', Icons.person_outline_rounded, 3),
    _SearchHit('Sales report', 'Reports · TZS 2.84M sample period', Icons.insights_rounded, 4),
    _SearchHit('Masaki dispatch', 'Dispatch · sample rider and delivery pins', Icons.map_outlined, 5),
    _SearchHit('Kariakoo dispatch', 'Dispatch · sample delivery zone', Icons.map_outlined, 5),
  ];

  List<_SearchHit> get _matches {
    final term = query.trim().toLowerCase();
    if (term.isEmpty) return _index.take(6).toList();
    return _index.where((item) => '${item.title} ${item.detail}'.toLowerCase().contains(term)).toList();
  }

  @override
  List<Widget> buildActions(BuildContext context) => [
    if (query.isNotEmpty) IconButton(tooltip: 'Clear search', onPressed: () => query = '', icon: const Icon(Icons.close_rounded)),
  ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(tooltip: 'Close search', onPressed: () => close(context, null), icon: const Icon(Icons.arrow_back_rounded));

  @override
  Widget buildResults(BuildContext context) => _buildMatches(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildMatches(context);

  Widget _buildMatches(BuildContext context) {
    final matches = _matches;
    if (matches.isEmpty) return const Center(child: Text('No matches yet. Try a dish, guest or neighbourhood.'));
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
      itemCount: matches.length + (query.isEmpty ? 1 : 0),
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        if (query.isEmpty && index == 0) return const Padding(padding: EdgeInsets.fromLTRB(4, 8, 4, 12), child: Text('QUICK JUMPS', style: TextStyle(fontSize: 9, letterSpacing: 1.4, color: AltraColors.muted, fontWeight: FontWeight.w800)));
        final item = matches[query.isEmpty ? index - 1 : index];
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          leading: Container(width: 34, height: 34, decoration: BoxDecoration(color: AltraColors.paleOrange, borderRadius: BorderRadius.circular(11)), child: Icon(item.icon, color: AltraColors.orange, size: 17)),
          title: Text(item.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          subtitle: Text(item.detail, style: const TextStyle(fontSize: 10)),
          trailing: const Icon(Icons.north_east_rounded, size: 15, color: AltraColors.muted),
          onTap: () {
            close(context, item);
            onNavigate(item.destination);
          },
        );
      },
    );
  }
}

Future<void> _showSettings(BuildContext context, {required String userEmail, VoidCallback? onSignOut}) async {
  var orderAlerts = true;
  var soundOn = false;
  try {
    orderAlerts = await DemoStore.loadSetting('order-alerts', fallback: true);
    soundOn = await DemoStore.loadSetting('kitchen-sounds', fallback: false);
  } catch (_) {
    // Defaults remain available if the platform preferences plugin is unavailable.
  }
  if (!context.mounted) return;
  showDialog<void>(context: context, builder: (dialogContext) => StatefulBuilder(builder: (context, setDialogState) => AlertDialog(
    title: const Text('Restaurant settings'),
    content: Column(mainAxisSize: MainAxisSize.min, children: [
      ListTile(contentPadding: EdgeInsets.zero, leading: const CircleAvatar(backgroundColor: AltraColors.paleOrange, child: Icon(Icons.storefront_rounded, color: AltraColors.orange)), title: const Text('Altra Kitchen', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)), subtitle: Text('$userEmail · Demo session', style: const TextStyle(fontSize: 11))),
      const Divider(),
      SwitchListTile(contentPadding: EdgeInsets.zero, value: orderAlerts, onChanged: (value) { setDialogState(() => orderAlerts = value); _persistSetting('order-alerts', value); }, title: const Text('New order alerts', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)), subtitle: const Text('Stay in the loop as orders arrive', style: TextStyle(fontSize: 10))),
      SwitchListTile(contentPadding: EdgeInsets.zero, value: soundOn, onChanged: (value) { setDialogState(() => soundOn = value); _persistSetting('kitchen-sounds', value); }, title: const Text('Kitchen sounds', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)), subtitle: const Text('A gentle chime for new tickets', style: TextStyle(fontSize: 10))),
    ]),
    actions: [
      if (onSignOut != null) TextButton(onPressed: () { Navigator.pop(dialogContext); onSignOut(); }, child: const Text('Sign out')),
      TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Done')),
    ],
  )));
}
