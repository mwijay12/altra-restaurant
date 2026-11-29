import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/demo_store.dart';
import '../services/receipt_pdf.dart';
import '../theme/app_theme.dart';

class PanelCard extends StatelessWidget {
  const PanelCard({super.key, required this.child, this.padding = const EdgeInsets.all(20)});
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Container(padding: padding, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AltraColors.line, width: .8), boxShadow: [BoxShadow(color: const Color(0xFF3D2815).withOpacity(.025), blurRadius: 22, offset: const Offset(0, 8))]), child: child);
}

class _FilmGrainPainter extends CustomPainter {
  _FilmGrainPainter() : _points = List.generate(440, (i) => Offset(math.Random(i * 97 + 13).nextDouble(), math.Random(i * 97 + 29).nextDouble()));
  final List<Offset> _points;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(.09);
    for (var i = 0; i < _points.length; i++) {
      final point = _points[i];
      canvas.drawCircle(Offset(point.dx * size.width, point.dy * size.height), i % 7 == 0 ? .8 : .45, paint);
    }
  }
  @override
  bool shouldRepaint(covariant _FilmGrainPainter oldDelegate) => false;
}

class WelcomeBanner extends StatelessWidget {
  const WelcomeBanner({super.key});
  @override
  Widget build(BuildContext context) => ClipRRect(borderRadius: BorderRadius.circular(23), child: SizedBox(height: 174, width: double.infinity, child: Stack(fit: StackFit.expand, children: [
    Image.asset('assets/images/altra-food-feature.jpg', fit: BoxFit.cover),
    IgnorePointer(child: CustomPaint(painter: _FilmGrainPainter(), size: Size.infinite)),
    DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [const Color(0xFF211C17).withOpacity(.93), const Color(0xFF211C17).withOpacity(.73), const Color(0xFF211C17).withOpacity(.05)]))),
    Positioned(left: 24, top: 20, bottom: 18, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
      Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF9EE1AE), shape: BoxShape.circle)), const SizedBox(width: 7), const Text('KARIBU BACK, AMINA', style: TextStyle(color: Color(0xFFFFC6A3), fontSize: 9, fontWeight: FontWeight.w800, letterSpacing: 1.6))]),
      const SizedBox(height: 11), const Text('Make today\ndelicious.', style: TextStyle(color: Colors.white, fontSize: 27, height: 1.04, fontWeight: FontWeight.w800, letterSpacing: -.7)),
      const SizedBox(height: 9), Text('Your kitchen is humming. Here’s the pulse of your restaurant.', style: TextStyle(color: Colors.white.withOpacity(.73), fontSize: 10, height: 1.4)),
    ]))),
    if (MediaQuery.sizeOf(context).width > 600) Positioned(right: 22, top: 20, child: Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8), decoration: BoxDecoration(color: Colors.white.withOpacity(.14), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white.withOpacity(.2))), child: const Row(children: [Icon(Icons.wb_sunny_outlined, color: Color(0xFFFFD8A2), size: 14), SizedBox(width: 7), Text('Dinner rush in 42 min', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700))]))),
  ])));
}

class MetricsGrid extends StatelessWidget {
  const MetricsGrid({super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final columns = constraints.maxWidth >= 1050 ? 4 : constraints.maxWidth >= 560 ? 2 : 1;
    const gap = 12.0;
    final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
    const items = [
      _MetricData('Gross sales', 'TZS 2.84M', '+12.8%', Icons.payments_outlined, AltraColors.paleOrange, AltraColors.orange, 'vs yesterday'),
      _MetricData('Orders today', '186', '+8.2%', Icons.receipt_long_outlined, AltraColors.paleGreen, AltraColors.green, 'vs yesterday'),
      _MetricData('Average ticket', 'TZS 15.3K', '+4.6%', Icons.shopping_bag_outlined, AltraColors.lilac, Color(0xFF705BC1), 'vs yesterday'),
      _MetricData('Happy regulars', '92.4%', '+2.1%', Icons.favorite_border_rounded, Color(0xFFFCECF0), Color(0xFFD55D79), '4.8 ★ guest score'),
    ];
    return Wrap(spacing: gap, runSpacing: gap, children: items.map((data) => SizedBox(width: width, child: _MetricCard(data: data))).toList());
  });
}

class _MetricData {
  const _MetricData(this.title, this.value, this.change, this.icon, this.tint, this.color, this.caption);
  final String title, value, change, caption;
  final IconData icon;
  final Color tint, color;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.data});
  final _MetricData data;
  @override
  Widget build(BuildContext context) => PanelCard(padding: const EdgeInsets.fromLTRB(16, 15, 16, 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Container(width: 32, height: 32, decoration: BoxDecoration(color: data.tint, borderRadius: BorderRadius.circular(11)), child: Icon(data.icon, color: data.color, size: 17)), const Spacer(), Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4), decoration: BoxDecoration(color: AltraColors.paleGreen, borderRadius: BorderRadius.circular(8)), child: Text(data.change, style: const TextStyle(fontSize: 9, color: AltraColors.green, fontWeight: FontWeight.w800)))]),
    const SizedBox(height: 15), Text(data.title, style: const TextStyle(fontSize: 10, color: AltraColors.muted, fontWeight: FontWeight.w600)),
    const SizedBox(height: 4), FittedBox(alignment: Alignment.centerLeft, fit: BoxFit.scaleDown, child: Text(data.value, style: const TextStyle(fontSize: 22, height: 1.1, color: AltraColors.ink, fontWeight: FontWeight.w800, letterSpacing: -.8))),
    const SizedBox(height: 6), Text(data.caption, style: const TextStyle(fontSize: 9, color: Color(0xFFAAA69F))),
  ]));
}

class SalesChart extends StatelessWidget {
  const SalesChart({super.key, required this.range, required this.onRangeChanged});
  final String range;
  final ValueChanged<String> onRangeChanged;
  @override
  Widget build(BuildContext context) => PanelCard(padding: const EdgeInsets.fromLTRB(19, 18, 19, 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    LayoutBuilder(builder: (context, constraints) {
      const title = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Sales overview', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: -.2)),
        SizedBox(height: 4),
        Text('Revenue through the day', style: TextStyle(fontSize: 10, color: AltraColors.muted)),
      ]);
      final rangeControls = Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: AltraColors.cream, borderRadius: BorderRadius.circular(10)),
        child: Row(mainAxisSize: MainAxisSize.min, children: ['Today', 'Week', 'Month'].map((item) => GestureDetector(
          onTap: () => onRangeChanged(item),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(color: range == item ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(8)),
            child: Text(item, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: range == item ? AltraColors.ink : AltraColors.muted)),
          ),
        )).toList()),
      );
      if (constraints.maxWidth < 370) {
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          title,
          const SizedBox(height: 8),
          Align(alignment: Alignment.centerRight, child: rangeControls),
        ]);
      }
      return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: title), rangeControls]);
    }),
    const SizedBox(height: 13),
    const Wrap(spacing: 9, runSpacing: 6, crossAxisAlignment: WrapCrossAlignment.center, children: [
      Text('TZS 2,840,000', style: TextStyle(fontSize: 22, color: AltraColors.ink, fontWeight: FontWeight.w800, letterSpacing: -.7)),
      Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.trending_up_rounded, color: AltraColors.green, size: 15), SizedBox(width: 5), Text('12.8%', style: TextStyle(fontSize: 9, color: AltraColors.green, fontWeight: FontWeight.w800))]),
    ]),
    const SizedBox(height: 12),
    SizedBox(height: 138, width: double.infinity, child: CustomPaint(painter: _SalesChartPainter(animateSeed: range == 'Today' ? 0 : range == 'Week' ? 1 : 2))),
    const SizedBox(height: 6),
    const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('8 AM', style: _axisStyle), Text('10 AM', style: _axisStyle), Text('12 PM', style: _axisStyle), Text('2 PM', style: _axisStyle), Text('4 PM', style: _axisStyle), Text('6 PM', style: _axisStyle), Text('8 PM', style: _axisStyle)]),
  ]));
}

const _axisStyle = TextStyle(fontSize: 8, color: Color(0xFFAAA69F), fontWeight: FontWeight.w500);

class _SalesChartPainter extends CustomPainter {
  _SalesChartPainter({required this.animateSeed});
  final int animateSeed;
  @override
  void paint(Canvas canvas, Size size) {
    final chartRect = Rect.fromLTWH(0, 4, size.width, size.height - 8);
    final grid = Paint()..color = AltraColors.line.withOpacity(.72)..strokeWidth = 1;
    for (var row = 0; row < 4; row++) {
      final y = chartRect.top + chartRect.height * row / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    final values = animateSeed == 0
        ? [24, 37, 31, 54, 46, 70, 59, 83, 66, 74, 100, 78, 91, 71, 85, 63, 72, 48, 58, 36]
        : animateSeed == 1
            ? [28, 41, 36, 48, 62, 52, 75, 69, 85, 77, 92, 83, 100, 75, 87, 65, 76, 55, 63, 42]
            : [32, 26, 45, 50, 43, 61, 68, 59, 82, 76, 88, 74, 94, 86, 100, 80, 72, 56, 63, 48];
    final gap = 3.5;
    final barWidth = (size.width - gap * (values.length - 1)) / values.length;
    for (var i = 0; i < values.length; i++) {
      final height = chartRect.height * values[i] / 110;
      final rect = RRect.fromRectAndRadius(Rect.fromLTWH(i * (barWidth + gap), chartRect.bottom - height, barWidth, height), const Radius.circular(4));
      final paint = Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: i == 10 ? [AltraColors.orange, const Color(0xFFFFB37D)] : [const Color(0xFFFFC39F), const Color(0xFFFFE7D7)]).createShader(rect.outerRect);
      canvas.drawRRect(rect, paint);
    }
    final markerX = 10 * (barWidth + gap) + barWidth / 2;
    final markerHeight = chartRect.height * values[10] / 110;
    final markerY = chartRect.bottom - markerHeight;
    canvas.drawLine(Offset(markerX, markerY - 9), Offset(markerX, chartRect.bottom), Paint()..color = AltraColors.orange.withOpacity(.35)..strokeWidth = 1..style = PaintingStyle.stroke);
    canvas.drawCircle(Offset(markerX, markerY), 4, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(markerX, markerY), 3, Paint()..color = AltraColors.orange);
  }
  @override
  bool shouldRepaint(covariant _SalesChartPainter oldDelegate) => oldDelegate.animateSeed != animateSeed;
}

class TodayPulsePanel extends StatelessWidget {
  const TodayPulsePanel({super.key});
  @override
  Widget build(BuildContext context) => PanelCard(padding: const EdgeInsets.fromLTRB(19, 18, 19, 16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Row(children: [Expanded(child: Text('Today’s pulse', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: -.2))), Icon(Icons.more_horiz_rounded, color: AltraColors.muted)]),
    const SizedBox(height: 4), const Text('A quick look around the kitchen', style: TextStyle(fontSize: 10, color: AltraColors.muted)),
    const SizedBox(height: 18),
    const _PulseLine(label: 'Orders in progress', value: '08', icon: Icons.local_fire_department_outlined, color: AltraColors.orange, tint: AltraColors.paleOrange, trailing: '2 need a look'),
    const Divider(height: 22),
    const _PulseLine(label: 'Ready for pickup', value: '03', icon: Icons.shopping_bag_outlined, color: Color(0xFF6959B8), tint: AltraColors.lilac, trailing: 'On schedule'),
    const Divider(height: 22),
    const _PulseLine(label: 'Delivery partners', value: '12', icon: Icons.delivery_dining_rounded, color: AltraColors.green, tint: AltraColors.paleGreen, trailing: 'All nearby'),
    const SizedBox(height: 17),
    Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFFF8F0), borderRadius: BorderRadius.circular(14)), child: Row(children: [const Icon(Icons.lightbulb_outline_rounded, color: AltraColors.orange, size: 16), const SizedBox(width: 9), Expanded(child: Text('Your 6–8 PM window is usually busiest. Prep one extra batch of chipsi.', style: TextStyle(color: AltraColors.ink.withOpacity(.78), fontSize: 9, height: 1.45, fontWeight: FontWeight.w500)))])),
  ]));
}

class _PulseLine extends StatelessWidget {
  const _PulseLine({required this.label, required this.value, required this.icon, required this.color, required this.tint, required this.trailing});
  final String label, value, trailing;
  final IconData icon;
  final Color color, tint;
  @override
  Widget build(BuildContext context) => Row(children: [Container(width: 34, height: 34, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(11)), child: Icon(icon, size: 17, color: color)), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 9, color: AltraColors.muted)), const SizedBox(height: 3), Text(trailing, style: const TextStyle(fontSize: 9, color: AltraColors.green, fontWeight: FontWeight.w700))])), Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: -.6, color: AltraColors.ink))]);
}

class OrdersPanel extends StatefulWidget {
  const OrdersPanel({super.key, this.onViewAll, this.fullPage = false, this.editable = true});
  final VoidCallback? onViewAll;
  final bool fullPage;
  final bool editable;

  @override
  State<OrdersPanel> createState() => _OrdersPanelState();
}

class _OrdersPanelState extends State<OrdersPanel> {
  static const _orders = [
    _Order('#AL-2841', 'Neema M.', 'Mishkaki platter', '18:42', 'Preparing', 'TZS 28,000'),
    _Order('#AL-2840', 'Baraka J.', 'Chipsi kuku', '18:39', 'On the way', 'TZS 19,500'),
    _Order('#AL-2839', 'Zawadi P.', 'Coconut curry bowl', '18:35', 'Ready', 'TZS 24,000'),
    _Order('#AL-2838', 'Amani K.', 'Viazi karai + chai', '18:31', 'Preparing', 'TZS 16,000'),
    _Order('#AL-2837', 'Tunu R.', 'Mishkaki platter', '18:26', 'On the way', 'TZS 28,000'),
    _Order('#AL-2836', 'Rashid M.', 'Zanzibar pilau', '18:22', 'Ready', 'TZS 22,000'),
    _Order('#AL-2835', 'Diana B.', 'Urojo special', '18:17', 'Preparing', 'TZS 18,000'),
    _Order('#AL-2834', 'Yusuf A.', 'Samaki wa kupaka', '18:11', 'On the way', 'TZS 32,000'),
  ];
  final Map<String, String> _statuses = {};
  String _filter = 'All orders';

  @override
  void initState() {
    super.initState();
    if (widget.editable) _restoreStatuses();
  }

  Future<void> _restoreStatuses() async {
    try {
      final saved = await DemoStore.loadOrderStatuses();
      if (!mounted || saved.isEmpty || _statuses.isNotEmpty) return;
      setState(() => _statuses.addAll(saved));
    } catch (_) {
      // Keep the sample orders usable if local storage is unavailable.
    }
  }

  Future<void> _persistStatuses() async {
    try {
      await DemoStore.saveOrderStatuses(_statuses);
    } catch (_) {
      // Session interactions still work if a platform has no preferences store.
    }
  }

  void _setStatus(_Order order, String status) {
    setState(() => _statuses[order.id] = status);
    _persistStatuses();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${order.id} moved to $status'), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2)));
  }

  @override
  Widget build(BuildContext context) => PanelCard(padding: const EdgeInsets.fromLTRB(19, 18, 19, 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Recent orders', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: -.2)), SizedBox(height: 4), Text(widget.editable ? 'Tap a status to move an order along.' : 'Latest snapshot from the service floor.', style: TextStyle(fontSize: 10, color: AltraColors.muted))])), if (widget.editable) PopupMenuButton<String>(tooltip: 'Filter orders', onSelected: (value) => setState(() => _filter = value), itemBuilder: (context) => ['All orders', 'Preparing', 'Ready', 'On the way', 'Delivered'].map((value) => PopupMenuItem(value: value, child: Text(value, style: const TextStyle(fontSize: 11)))).toList(), child: Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7), decoration: BoxDecoration(color: AltraColors.cream, borderRadius: BorderRadius.circular(10)), child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.filter_list_rounded, size: 13, color: AltraColors.muted), const SizedBox(width: 5), Text(_filter == 'All orders' ? 'Filter' : _filter, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AltraColors.ink)), const Icon(Icons.expand_more_rounded, size: 13, color: AltraColors.muted)]))), if (widget.onViewAll != null) TextButton(onPressed: widget.onViewAll, child: const Row(children: [Text('View all', style: TextStyle(color: AltraColors.orange, fontSize: 10, fontWeight: FontWeight.w700)), SizedBox(width: 4), Icon(Icons.arrow_forward_rounded, size: 13, color: AltraColors.orange)]))]),
    const SizedBox(height: 10),
    const Divider(height: 1),
    LayoutBuilder(builder: (context, constraints) {
      final tableWidth = math.max(constraints.maxWidth, widget.fullPage ? 760.0 : 580.0).toDouble();
      return SingleChildScrollView(scrollDirection: Axis.horizontal, child: SizedBox(width: tableWidth, child: Column(children: [
        const Padding(padding: EdgeInsets.symmetric(vertical: 11), child: Row(children: [_TableCell('ORDER', flex: 2), _TableCell('CUSTOMER', flex: 2), _TableCell('ITEM', flex: 3), _TableCell('TIME', flex: 1), _TableCell('STATUS', flex: 2), _TableCell('TOTAL', flex: 2, align: TextAlign.right), SizedBox(width: 36)])),
        ..._orders.where((order) => _filter == 'All orders' || (_statuses[order.id] ?? order.status) == _filter).map((order) => _OrderRow(order: order.copyWith(status: _statuses[order.id] ?? order.status), onStatusChanged: (status) => _setStatus(order, status), editable: widget.editable)),
      ])));
    }),
  ]));
}

class _Order {
  const _Order(this.id, this.customer, this.item, this.time, this.status, this.total);
  final String id, customer, item, time, status, total;
  _Order copyWith({String? status}) => _Order(id, customer, item, time, status ?? this.status, total);
}

class _TableCell extends StatelessWidget {
  const _TableCell(this.text, {required this.flex, this.align = TextAlign.left});
  final String text;
  final int flex;
  final TextAlign align;
  @override
  Widget build(BuildContext context) => Expanded(flex: flex, child: Text(text, textAlign: align, style: const TextStyle(color: Color(0xFFAAA69F), fontSize: 8, fontWeight: FontWeight.w800, letterSpacing: .8)));
}

class _OrderRow extends StatelessWidget {
  const _OrderRow({required this.order, required this.onStatusChanged, required this.editable});
  final _Order order;
  final ValueChanged<String> onStatusChanged;
  final bool editable;

  Widget _statusChip(Color background, Color foreground, {bool showArrow = false}) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
    decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(8)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Text(order.status, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: foreground, fontSize: 7.5, fontWeight: FontWeight.w700)),
      if (showArrow) ...[const SizedBox(width: 2), Icon(Icons.expand_more_rounded, size: 10, color: foreground)],
    ]),
  );

  @override
  Widget build(BuildContext context) {
    final completed = order.status == 'Ready' || order.status == 'Delivered';
    final statusColor = completed ? AltraColors.green : order.status == 'On the way' ? const Color(0xFF6959B8) : AltraColors.orange;
    final statusBg = completed ? AltraColors.paleGreen : order.status == 'On the way' ? AltraColors.lilac : AltraColors.paleOrange;
    return Container(height: 48, decoration: const BoxDecoration(border: Border(top: BorderSide(color: AltraColors.line, width: .6))), child: Row(children: [
      _TableCell(order.id, flex: 2).bold(),
      Expanded(flex: 2, child: Row(children: [CircleAvatar(radius: 12, backgroundColor: const Color(0xFFF4EFE8), child: Text(order.customer.split(' ').map((e) => e[0]).take(2).join(), style: const TextStyle(fontSize: 7, color: AltraColors.ink, fontWeight: FontWeight.w800))), const SizedBox(width: 7), Expanded(child: Text(order.customer, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: AltraColors.ink)))])),
      _TableCell(order.item, flex: 3), _TableCell(order.time, flex: 1),
      Expanded(flex: 2, child: Align(alignment: Alignment.centerLeft, child: editable ? PopupMenuButton<String>(tooltip: 'Update order status', onSelected: onStatusChanged, itemBuilder: (context) => ['Preparing', 'Ready', 'On the way', 'Delivered'].map((status) => PopupMenuItem(value: status, child: Text(status, style: const TextStyle(fontSize: 11)))).toList(), child: _statusChip(statusBg, statusColor, showArrow: true)) : _statusChip(statusBg, statusColor))),
      Expanded(flex: 2, child: Text(order.total, textAlign: TextAlign.right, style: const TextStyle(fontSize: 9, color: AltraColors.ink, fontWeight: FontWeight.w700))),
      SizedBox(width: 36, child: IconButton(
        tooltip: 'Share PDF receipt',
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        iconSize: 16,
        color: AltraColors.orange,
        onPressed: () async {
          try {
            await ReceiptPdf.shareOrder(orderId: order.id, customer: order.customer, item: order.item, total: order.total, status: order.status, time: order.time);
          } catch (_) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not create the receipt PDF. Please try again.'), behavior: SnackBarBehavior.floating));
          }
        },
        icon: const Icon(Icons.picture_as_pdf_outlined),
      )),
    ]));
  }
}

extension on _TableCell {
  Widget bold() => Expanded(flex: flex, child: Text(text, style: const TextStyle(fontSize: 9, color: AltraColors.orange, fontWeight: FontWeight.w700)));
}

class MenuPanel extends StatefulWidget {
  const MenuPanel({super.key, this.editable = true});
  final bool editable;

  @override
  State<MenuPanel> createState() => _MenuPanelState();
}

class _MenuPanelState extends State<MenuPanel> {
  final List<_DishData> _dishes = [
    const _DishData('Mishkaki platter', 'Beef · house pili pili', '84 sold', 'TZS 28k', Icons.kebab_dining_rounded, AltraColors.paleOrange),
    const _DishData('Chipsi kuku', 'Crispy · customer favourite', '67 sold', 'TZS 19.5k', Icons.lunch_dining_rounded, AltraColors.paleGreen),
    const _DishData('Coconut curry bowl', 'Plant-rich · coastal spice', '51 sold', 'TZS 24k', Icons.ramen_dining_rounded, AltraColors.lilac),
    const _DishData('Viazi karai + chai', 'Crispy potatoes · spiced tea', '43 sold', 'TZS 16k', Icons.breakfast_dining_rounded, Color(0xFFFFF0D8)),
    const _DishData('Zanzibar pilau', 'Fragrant rice · coastal masala', '38 sold', 'TZS 22k', Icons.rice_bowl_rounded, Color(0xFFEAF2E6)),
    const _DishData('Urojo special', 'Zanzibar mix · tangy coconut', '31 sold', 'TZS 18k', Icons.soup_kitchen_rounded, Color(0xFFFFE6DF)),
    const _DishData('Samaki wa kupaka', 'Grilled fish · coconut sauce', '24 sold', 'TZS 32k', Icons.set_meal_rounded, Color(0xFFE5F0F2)),
    const _DishData('Chapati mayai', 'Layered chapati · egg masala', '21 sold', 'TZS 14k', Icons.bakery_dining_rounded, Color(0xFFF0EDFA)),
  ];
  bool _hasUserChanges = false;
  List<_DishData> get _visibleDishes => widget.editable ? _dishes : _dishes.take(3).toList();

  @override
  void initState() {
    super.initState();
    if (widget.editable) _restoreDishes();
  }

  Future<void> _restoreDishes() async {
    try {
      if (!await DemoStore.hasSavedDishes()) return;
      final saved = await DemoStore.loadDishes();
      if (!mounted || _hasUserChanges) return;
      setState(() {
        _dishes
          ..clear()
          ..addAll(saved.map(_DishData.fromMap));
      });
    } catch (_) {
      // The preset menu stays available if local storage cannot be read.
    }
  }

  Future<void> _persistDishes() async {
    try {
      await DemoStore.saveDishes(_dishes.map((dish) => dish.toMap()).toList());
    } catch (_) {
      // Keep the in-memory demo usable if local storage cannot be written.
    }
  }

  Future<void> _addDish() async {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final result = await showDialog<_DishData>(context: context, builder: (context) => AlertDialog(
      title: const Text('Add a menu favourite'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: nameController, autofocus: true, decoration: const InputDecoration(labelText: 'Dish name', hintText: 'e.g. Zanzibar pilau')),
        const SizedBox(height: 12),
        TextField(controller: priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price in TZS', hintText: '18000')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () {
          final name = nameController.text.trim();
          final amount = int.tryParse(priceController.text.trim().replaceAll(',', ''));
          if (name.isEmpty || amount == null || amount <= 0) return;
          Navigator.pop(context, _DishData(name, 'Just added · your menu', '0 sold', 'TZS $amount', Icons.ramen_dining_rounded, AltraColors.lilac));
        }, child: const Text('Add dish')),
      ],
    ));
    nameController.dispose();
    priceController.dispose();
    if (result == null || !mounted) return;
    setState(() {
      _hasUserChanges = true;
      _dishes.insert(0, result);
    });
    _persistDishes();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${result.name} added to this demo menu'), behavior: SnackBarBehavior.floating));
  }

  Future<void> _editDish(int index) async {
    final dish = _dishes[index];
    final nameController = TextEditingController(text: dish.name);
    final priceController = TextEditingController(text: dish.price.replaceFirst('TZS', '').trim().replaceAll(',', ''));
    final result = await showDialog<_DishData>(context: context, builder: (context) => AlertDialog(
      title: const Text('Edit menu item'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: nameController, autofocus: true, decoration: const InputDecoration(labelText: 'Dish name')),
        const SizedBox(height: 12),
        TextField(controller: priceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price in TZS')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: () {
          final name = nameController.text.trim();
          final amount = int.tryParse(priceController.text.trim().replaceAll(',', ''));
          if (name.isEmpty || amount == null || amount <= 0) return;
          Navigator.pop(context, _DishData(name, dish.detail, dish.units, 'TZS $amount', dish.icon, dish.color));
        }, child: const Text('Save changes')),
      ],
    ));
    nameController.dispose();
    priceController.dispose();
    if (result == null || !mounted) return;
    setState(() {
      _hasUserChanges = true;
      _dishes[index] = result;
    });
    _persistDishes();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${result.name} updated'), behavior: SnackBarBehavior.floating));
  }

  Future<void> _deleteDish(int index) async {
    final dish = _dishes[index];
    final confirmed = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('Remove this dish?'),
      content: Text('${dish.name} will be removed from this device’s demo menu.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep dish')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Remove')),
      ],
    ));
    if (confirmed != true || !mounted) return;
    setState(() {
      _hasUserChanges = true;
      _dishes.removeAt(index);
    });
    _persistDishes();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${dish.name} removed from the demo menu'), behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) => PanelCard(padding: const EdgeInsets.fromLTRB(18, 17, 18, 15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [const Expanded(child: Text('Little crowd-pleasers', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: -.2)),), if (widget.editable) TextButton.icon(onPressed: _addDish, icon: const Icon(Icons.add_rounded, size: 14), label: const Text('Add dish', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700)), style: TextButton.styleFrom(foregroundColor: AltraColors.orange, visualDensity: VisualDensity.compact))]),
    const SizedBox(height: 4), const Text('Your most-loved plates this week', style: TextStyle(fontSize: 10, color: AltraColors.muted)),
    const SizedBox(height: 13),
    if (_visibleDishes.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 18), child: Center(child: Text('Your menu is clear for now. Add a dish to start fresh.', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: AltraColors.muted)))),
    for (var index = 0; index < _visibleDishes.length; index++) ...[
      if (index > 0) const Divider(height: 18),
      _DishRow(rank: (index + 1).toString().padLeft(2, '0'), name: _visibleDishes[index].name, detail: _visibleDishes[index].detail, units: _visibleDishes[index].units, price: _visibleDishes[index].price, icon: _visibleDishes[index].icon, color: _visibleDishes[index].color, onEdit: widget.editable ? () => _editDish(index) : null, onDelete: widget.editable ? () => _deleteDish(index) : null),
    ],
  ]));
}

class _DishData {
  const _DishData(this.name, this.detail, this.units, this.price, this.icon, this.color);
  _DishData.fromMap(Map<String, String> values)
      : name = values['name'] ?? 'New dish',
        detail = values['detail'] ?? 'Added to your menu',
        units = values['units'] ?? '0 sold',
        price = values['price'] ?? 'TZS 0',
        icon = Icons.ramen_dining_rounded,
        color = AltraColors.lilac;

  final String name, detail, units, price;
  final IconData icon;
  final Color color;

  Map<String, String> toMap() => {'name': name, 'detail': detail, 'units': units, 'price': price};
}

class _DishRow extends StatelessWidget {
  const _DishRow({required this.rank, required this.name, required this.detail, required this.units, required this.price, required this.icon, required this.color, this.onEdit, this.onDelete});
  final String rank, name, detail, units, price;
  final IconData icon;
  final Color color;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  @override
  Widget build(BuildContext context) => Row(children: [
    Text(rank, style: const TextStyle(fontSize: 9, color: Color(0xFFB8B3AB), fontWeight: FontWeight.w800)),
    const SizedBox(width: 9),
    Container(width: 36, height: 36, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: AltraColors.ink.withOpacity(.72), size: 18)),
    const SizedBox(width: 10),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AltraColors.ink)), const SizedBox(height: 3), Text(detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 8, color: AltraColors.muted))])),
    Text(units, style: const TextStyle(fontSize: 9, color: AltraColors.muted)),
    const SizedBox(width: 9),
    Text(price, style: const TextStyle(fontSize: 9, color: AltraColors.ink, fontWeight: FontWeight.w700)),
    if (onEdit != null && onDelete != null) PopupMenuButton<String>(tooltip: 'Manage dish', onSelected: (action) => action == 'edit' ? onEdit!() : onDelete!(), itemBuilder: (context) => const [PopupMenuItem(value: 'edit', child: Text('Edit dish')), PopupMenuItem(value: 'delete', child: Text('Remove dish'))], icon: const Icon(Icons.more_horiz_rounded, size: 17), padding: EdgeInsets.zero),
  ]);
}

class InsightCard extends StatelessWidget {
  const InsightCard({super.key});
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFFEEE2), Color(0xFFFFF7F0), Color(0xFFFFE3D0)]), border: Border.all(color: const Color(0xFFF5D9C6))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Container(width: 30, height: 30, decoration: BoxDecoration(color: Colors.white.withOpacity(.72), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.auto_awesome_rounded, size: 16, color: AltraColors.orange)), const Spacer(), const Icon(Icons.north_east_rounded, size: 15, color: AltraColors.orange)]),
    const SizedBox(height: 15), const Text('A bright idea for tonight', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AltraColors.ink)),
    const SizedBox(height: 7), const Text('Your mishkaki platter is having a moment. Try a “2 for 1” add-on with tamarind soda between 6 and 8 PM.', style: TextStyle(fontSize: 10, height: 1.5, color: Color(0xFF70665E))),
    const SizedBox(height: 14), const Row(children: [Text('Explore this idea', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AltraColors.orange)), SizedBox(width: 5), Icon(Icons.arrow_forward_rounded, size: 13, color: AltraColors.orange)]),
  ]));
}

class AnalyticsPanel extends StatelessWidget {
  const AnalyticsPanel({super.key, required this.range, required this.onRangeChanged});
  final String range;
  final ValueChanged<String> onRangeChanged;

  Future<void> _copyReport(BuildContext context) async {
    final csv = [
      'Altra Studio demo report',
      'Period,$range',
      'Generated,2026-11-24',
      '',
      'Metric,Value',
      'Gross sales,"TZS 2,840,000"',
      'Orders,186',
      'Average delivery,24 minutes',
      '',
      'Neighbourhood,Sales TZS,Share',
      'Masaki,965600,34%',
      'Oyster Bay,653200,23%',
      'Mikocheni,511200,18%',
      'Upanga,426000,15%',
      'Kariakoo,284000,10%',
      '',
      'Dish,Units sold,Sales TZS',
      'Mishkaki platter,28,784000',
      'Chipsi kuku,24,468000',
      'Coconut curry bowl,19,456000',
      '',
      'Sample data only — not a live financial statement.',
    ].join('\\n');
    await Clipboard.setData(ClipboardData(text: csv));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demo report CSV copied to clipboard'), behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const MetricsGrid(), const SizedBox(height: 18),
    SalesChart(range: range, onRangeChanged: onRangeChanged), const SizedBox(height: 18),
    if (MediaQuery.sizeOf(context).width < 760) ...[const TodayPulsePanel(), const SizedBox(height: 18), const InsightCard()] else Row(crossAxisAlignment: CrossAxisAlignment.start, children: const [Expanded(child: TodayPulsePanel()), SizedBox(width: 18), Expanded(child: InsightCard())]),
    const SizedBox(height: 20),
    Row(children: [const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('The numbers behind the flavour', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: -.3)), SizedBox(height: 4), Text('Dar es Salaam · sample sales mix for this reporting period', style: TextStyle(fontSize: 10, color: AltraColors.muted))])), TextButton.icon(onPressed: () => _copyReport(context), icon: const Icon(Icons.file_download_outlined, size: 15), label: const Text('Copy CSV', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800)), style: TextButton.styleFrom(foregroundColor: AltraColors.orange))]),
    const SizedBox(height: 11),
    _ReportBreakdown(range: range),
  ]);
}

class _ReportBreakdown extends StatelessWidget {
  const _ReportBreakdown({required this.range});
  final String range;
  @override
  Widget build(BuildContext context) {
    final neighbourhoods = const [
      _ReportLine('Masaki', 'TZS 965,600', .34, AltraColors.orange),
      _ReportLine('Oyster Bay', 'TZS 653,200', .23, Color(0xFF705BC1)),
      _ReportLine('Mikocheni', 'TZS 511,200', .18, AltraColors.green),
      _ReportLine('Upanga', 'TZS 426,000', .15, Color(0xFFD48B50)),
      _ReportLine('Kariakoo', 'TZS 284,000', .10, Color(0xFF508E9B)),
    ];
    final dishes = const [
      _ReportLine('Mishkaki platter', '28 sold · TZS 784K', .86, AltraColors.orange),
      _ReportLine('Chipsi kuku', '24 sold · TZS 468K', .61, Color(0xFF705BC1)),
      _ReportLine('Coconut curry bowl', '19 sold · TZS 456K', .58, AltraColors.green),
      _ReportLine('Viazi karai + chai', '17 sold · TZS 272K', .35, Color(0xFFD48B50)),
    ];
    return LayoutBuilder(builder: (context, constraints) {
      final wide = constraints.maxWidth >= 760;
      final area = _ReportCard(title: 'Sales by neighbourhood', subtitle: '$range · TZS 2.84M total', icon: Icons.location_city_rounded, lines: neighbourhoods);
      final menu = _ReportCard(title: 'Menu performance', subtitle: 'Top dishes · units and gross sales', icon: Icons.restaurant_menu_rounded, lines: dishes);
      if (!wide) return Column(children: [area, const SizedBox(height: 14), menu]);
      return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: area), const SizedBox(width: 14), Expanded(child: menu)]);
    });
  }
}

class _ReportLine {
  const _ReportLine(this.label, this.value, this.progress, this.color);
  final String label, value;
  final double progress;
  final Color color;
}

class _ReportCard extends StatelessWidget {
  const _ReportCard({required this.title, required this.subtitle, required this.icon, required this.lines});
  final String title, subtitle;
  final IconData icon;
  final List<_ReportLine> lines;
  @override
  Widget build(BuildContext context) => PanelCard(padding: const EdgeInsets.fromLTRB(17, 17, 17, 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Container(width: 30, height: 30, decoration: BoxDecoration(color: AltraColors.paleOrange, borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: AltraColors.orange, size: 16)), const SizedBox(width: 9), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(subtitle, style: const TextStyle(fontSize: 8, color: AltraColors.muted))]))]),
    const SizedBox(height: 15),
    for (var index = 0; index < lines.length; index++) ...[
      if (index > 0) const SizedBox(height: 13),
      Row(children: [Expanded(child: Text(lines[index].label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600))), Text(lines[index].value, style: const TextStyle(fontSize: 8, color: AltraColors.muted, fontWeight: FontWeight.w700))]),
      const SizedBox(height: 6),
      ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: lines[index].progress, minHeight: 5, backgroundColor: AltraColors.cream, color: lines[index].color)),
    ],
  ]));
}

class CustomersPanel extends StatelessWidget {
  const CustomersPanel({super.key});
  @override
  Widget build(BuildContext context) => Column(children: [
    LayoutBuilder(builder: (context, constraints) { final cols = constraints.maxWidth > 650 ? 3 : 1; final w = (constraints.maxWidth - (cols - 1) * 12) / cols; return Wrap(spacing: 12, runSpacing: 12, children: [
      SizedBox(width: w, child: const _CustomerStat('Regulars this month', '1,284', '+18%', Icons.favorite_rounded, AltraColors.paleOrange, AltraColors.orange)),
      SizedBox(width: w, child: const _CustomerStat('First-time guests', '436', '+9.4%', Icons.waving_hand_rounded, AltraColors.lilac, Color(0xFF705BC1))),
      SizedBox(width: w, child: const _CustomerStat('Guest happiness', '4.8 / 5', 'Lovely work', Icons.star_rounded, AltraColors.paleGreen, AltraColors.green)),
    ]); }),
    const SizedBox(height: 18),
    PanelCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('The regulars club', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)), const SizedBox(height: 5), const Text('A few familiar faces making Altra their happy place.', style: TextStyle(fontSize: 10, color: AltraColors.muted)), const SizedBox(height: 14), const _GuestRow('NM', 'Neema M.', '12 visits · Oysterbay', 'TZS 348k', AltraColors.paleOrange), const Divider(height: 18), const _GuestRow('BJ', 'Baraka J.', '9 visits · Masaki', 'TZS 219k', AltraColors.paleGreen), const Divider(height: 18), const _GuestRow('ZP', 'Zawadi P.', '8 visits · Mikocheni', 'TZS 192k', AltraColors.lilac)])),
  ]);
}

class _CustomerStat extends StatelessWidget {
  const _CustomerStat(this.title, this.value, this.note, this.icon, this.tint, this.color);
  final String title, value, note;
  final IconData icon;
  final Color tint, color;
  @override
  Widget build(BuildContext context) => PanelCard(padding: const EdgeInsets.all(17), child: Row(children: [Container(width: 36, height: 36, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 18)), const SizedBox(width: 12), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 9, color: AltraColors.muted)), const SizedBox(height: 4), Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -.5)), const SizedBox(height: 3), Text(note, style: const TextStyle(fontSize: 8, color: AltraColors.green, fontWeight: FontWeight.w700))]))]));
}

class _GuestRow extends StatelessWidget {
  const _GuestRow(this.initials, this.name, this.detail, this.value, this.tint);
  final String initials, name, detail, value;
  final Color tint;
  @override
  Widget build(BuildContext context) => Row(children: [CircleAvatar(radius: 17, backgroundColor: tint, child: Text(initials, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: AltraColors.ink))), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(name, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)), const SizedBox(height: 3), Text(detail, style: const TextStyle(fontSize: 8, color: AltraColors.muted))])), Text(value, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800))]);
}
