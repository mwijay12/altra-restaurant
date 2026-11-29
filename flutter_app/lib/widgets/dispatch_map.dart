import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'dashboard_panels.dart';

class DispatchMapPanel extends StatefulWidget {
  const DispatchMapPanel({super.key});

  @override
  State<DispatchMapPanel> createState() => _DispatchMapPanelState();
}

class _DispatchMapPanelState extends State<DispatchMapPanel> {
  static const _jobs = <_DispatchJob>[
    _DispatchJob('AL-2841', 'Mishkaki platter', 'Masaki', 'Preparing', '12 min', 'TZS 28,000', Offset(.69, .32), Icons.kebab_dining_rounded),
    _DispatchJob('AL-2840', 'Chipsi kuku', 'Oyster Bay', 'On the way', '8 min', 'TZS 19,500', Offset(.58, .48), Icons.lunch_dining_rounded),
    _DispatchJob('AL-2839', 'Coconut curry bowl', 'Mikocheni', 'Ready', '17 min', 'TZS 24,000', Offset(.34, .24), Icons.ramen_dining_rounded),
    _DispatchJob('AL-2838', 'Viazi karai + chai', 'Upanga', 'Preparing', '21 min', 'TZS 16,000', Offset(.63, .73), Icons.coffee_rounded),
    _DispatchJob('AL-2837', 'Mishkaki platter', 'Kariakoo', 'On the way', '6 min', 'TZS 28,000', Offset(.38, .61), Icons.kebab_dining_rounded),
  ];
  static const _riders = <_RiderPin>[
    _RiderPin('Juma', 'Masaki', Offset(.76, .38)),
    _RiderPin('Asha', 'Mikocheni', Offset(.25, .31)),
    _RiderPin('Hamisi', 'Upanga', Offset(.70, .67)),
    _RiderPin('Neema', 'City Centre', Offset(.48, .76)),
  ];

  String _filter = 'All';
  String? _selectedJob = 'AL-2841';
  double _zoom = 1;

  _DispatchJob get _activeJob => _jobs.firstWhere((job) => job.id == _selectedJob, orElse: () => _jobs.first);

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width < 900;
    final filteredJobs = _filter == 'Riders' ? <_DispatchJob>[] : _jobs;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const _DispatchSummary(),
      const SizedBox(height: 15),
      if (isNarrow) ...[
        _mapCard(filteredJobs),
        const SizedBox(height: 14),
        _sidePanel(filteredJobs),
      ] else Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(flex: 7, child: _mapCard(filteredJobs)),
        const SizedBox(width: 16),
        Expanded(flex: 3, child: _sidePanel(filteredJobs)),
      ]),
      const SizedBox(height: 10),
      const Text('Illustrative Dar es Salaam dispatch schematic · sample orders and rider locations, not live GPS.', style: TextStyle(fontSize: 9, color: AltraColors.muted)),
    ]);
  }

  Widget _mapCard(List<_DispatchJob> visibleJobs) => Container(
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: AltraColors.line), boxShadow: [BoxShadow(color: AltraColors.ink.withOpacity(.035), blurRadius: 24, offset: const Offset(0, 8))]),
    child: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 12), child: Row(children: [
        const Icon(Icons.location_on_rounded, color: AltraColors.orange, size: 17),
        const SizedBox(width: 7),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Dar es Salaam', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)), SizedBox(height: 2), Text('Msasani Bay · city delivery network', style: TextStyle(fontSize: 9, color: AltraColors.muted))])),
        _MapFilter(value: _filter, onChanged: (value) => setState(() => _filter = value)),
      ])),
      ClipRRect(borderRadius: const BorderRadius.vertical(bottom: Radius.circular(21)), child: _mapCanvas(visibleJobs)),
    ]),
  );

  Widget _mapCanvas(List<_DispatchJob> visibleJobs) => LayoutBuilder(builder: (context, constraints) {
    final width = constraints.maxWidth;
    const height = 420.0;
    return SizedBox(height: height, width: double.infinity, child: ClipRect(child: Stack(children: [
      Positioned.fill(child: Transform.scale(scale: _zoom, child: SizedBox(width: width, height: height, child: Stack(children: [
        const Positioned.fill(child: CustomPaint(painter: _DarMapPainter())),
        _mapLabel('MIKOCHENI', .14, .17, width),
        _mapLabel('MASAKI', .65, .18, width),
        _mapLabel('OYSTER BAY', .47, .42, width),
        _mapLabel('UPANGA', .61, .66, width),
        _mapLabel('KARIAKOO', .24, .57, width),
        Positioned(right: width * .035, top: height * .39, child: Transform.rotate(angle: -math.pi / 2, child: Text('INDIAN OCEAN', style: TextStyle(color: const Color(0xFF4F7C82).withOpacity(.58), fontSize: 9, letterSpacing: 2.4, fontWeight: FontWeight.w800)))),
        Positioned(left: width * .38, top: height * .70, child: const _KitchenPin()),
        if (_filter != 'Riders')
          for (var index = 0; index < visibleJobs.length; index++)
            Positioned(left: width * visibleJobs[index].point.dx - 15, top: height * visibleJobs[index].point.dy - 17, child: _OrderMapPin(job: visibleJobs[index], selected: _selectedJob == visibleJobs[index].id, onTap: () => setState(() => _selectedJob = visibleJobs[index].id))),
        if (_filter != 'Orders')
          for (var index = 0; index < _riders.length; index++)
            Positioned(left: width * _riders[index].point.dx - 12, top: height * _riders[index].point.dy - 12, child: _RiderMapPin(rider: _riders[index], onTap: () => _showRider(_riders[index]))),
      ])))),
      Positioned(left: 14, top: 14, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: Colors.white.withOpacity(.9), borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white)), child: const Row(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.circle, color: AltraColors.green, size: 7), SizedBox(width: 6), Text('DEMO LIVE VIEW', style: TextStyle(fontSize: 8, letterSpacing: 1, fontWeight: FontWeight.w800, color: AltraColors.ink))]))),
      Positioned(right: 12, top: 12, child: Column(children: [
        _MapControl(icon: Icons.add_rounded, onTap: () => setState(() => _zoom = (_zoom + .12).clamp(1, 1.48).toDouble())),
        const SizedBox(height: 6),
        _MapControl(icon: Icons.remove_rounded, onTap: () => setState(() => _zoom = (_zoom - .12).clamp(1, 1.48).toDouble())),
      ])),
      Positioned(left: 12, bottom: 12, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7), decoration: BoxDecoration(color: Colors.white.withOpacity(.92), borderRadius: BorderRadius.circular(10)), child: Row(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.motorcycle_rounded, color: AltraColors.green, size: 13), const SizedBox(width: 5), Text('${_riders.length} riders', style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w700)), const SizedBox(width: 10), const Icon(Icons.receipt_long_rounded, color: AltraColors.orange, size: 12), const SizedBox(width: 5), Text('${_jobs.length} orders', style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w700))]))),
    ])));
  });

  Widget _mapLabel(String text, double x, double y, double mapWidth) => Positioned(left: mapWidth * x, top: 420 * y, child: IgnorePointer(child: Text(text, style: const TextStyle(color: Color(0xFF827E75), fontSize: 8, letterSpacing: 1.1, fontWeight: FontWeight.w800))));

  Widget _sidePanel(List<_DispatchJob> visibleJobs) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    PanelCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Expanded(child: Text('Dispatch pulse', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800))), Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5), decoration: BoxDecoration(color: AltraColors.paleGreen, borderRadius: BorderRadius.circular(8)), child: const Text('DINNER RUSH', style: TextStyle(fontSize: 7, color: AltraColors.green, fontWeight: FontWeight.w800, letterSpacing: .8)))]),
      const SizedBox(height: 14),
      _DispatchMetric(label: 'Active orders', value: '08', detail: 'Across 5 neighbourhoods', icon: Icons.receipt_long_rounded, color: AltraColors.orange, tint: AltraColors.paleOrange),
      const Divider(height: 20),
      _DispatchMetric(label: 'Riders nearby', value: '12', detail: '4 shown on this map', icon: Icons.motorcycle_rounded, color: AltraColors.green, tint: AltraColors.paleGreen),
      const Divider(height: 20),
      _DispatchMetric(label: 'Average delivery', value: '24 min', detail: '−3 min from last week', icon: Icons.timer_outlined, color: const Color(0xFF705BC1), tint: AltraColors.lilac),
    ])),
    const SizedBox(height: 12),
    if (_filter != 'Riders') PanelCard(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Expanded(child: Text('Selected delivery', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: .2))), Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4), decoration: BoxDecoration(color: _activeJob.status == 'Ready' ? AltraColors.paleGreen : AltraColors.paleOrange, borderRadius: BorderRadius.circular(7)), child: Text(_activeJob.status.toUpperCase(), style: TextStyle(fontSize: 7, color: _activeJob.status == 'Ready' ? AltraColors.green : AltraColors.orange, fontWeight: FontWeight.w800, letterSpacing: .5)))]),
      const SizedBox(height: 9),
      Text(_activeJob.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      Text('${_activeJob.id} · ${_activeJob.zone}', style: const TextStyle(fontSize: 9, color: AltraColors.muted)),
      const SizedBox(height: 10),
      Row(children: [const Icon(Icons.schedule_rounded, size: 13, color: AltraColors.orange), const SizedBox(width: 5), Text('ETA ${_activeJob.eta}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700)), const Spacer(), Text(_activeJob.amount, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800))]),
    ])),
    const SizedBox(height: 13),
    PanelCard(padding: const EdgeInsets.fromLTRB(16, 15, 16, 10), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [const Expanded(child: Text('On the move', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),), Text(_filter == 'Riders' ? '${_riders.length} riders' : '${visibleJobs.length} orders', style: const TextStyle(fontSize: 8, color: AltraColors.muted))]),
      const SizedBox(height: 9),
      if (_filter == 'Riders') ..._riders.map((rider) => _RiderListTile(rider: rider, onTap: () => _showRider(rider))) else ...visibleJobs.map((job) => _JobListTile(job: job, active: job.id == _selectedJob, onTap: () => setState(() => _selectedJob = job.id))),
      if (visibleJobs.isEmpty && _filter == 'Orders') const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('No deliveries in this view.', style: TextStyle(fontSize: 9, color: AltraColors.muted))),
    ])),
  ]);

  void _showRider(_RiderPin rider) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${rider.name} is available near ${rider.zone} · demo location'), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2)));
  }
}

class _DispatchSummary extends StatelessWidget {
  const _DispatchSummary();
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
    final cols = constraints.maxWidth > 650 ? 3 : 1;
    final width = (constraints.maxWidth - (cols - 1) * 12) / cols;
    return Wrap(spacing: 12, runSpacing: 12, children: [
      SizedBox(width: width, child: const _SummaryCard(icon: Icons.delivery_dining_rounded, label: 'Deliveries today', value: '186', note: '↑ 8.2% vs yesterday', tint: AltraColors.paleOrange, color: AltraColors.orange)),
      SizedBox(width: width, child: const _SummaryCard(icon: Icons.timer_rounded, label: 'Average drop-off', value: '24 min', note: '3 min faster this week', tint: AltraColors.paleGreen, color: AltraColors.green)),
      SizedBox(width: width, child: const _SummaryCard(icon: Icons.location_on_outlined, label: 'Neighbourhoods active', value: '05', note: 'Msasani to Kariakoo', tint: AltraColors.lilac, color: Color(0xFF705BC1))),
    ]);
  });
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.icon, required this.label, required this.value, required this.note, required this.tint, required this.color});
  final IconData icon;
  final String label, value, note;
  final Color tint, color;
  @override
  Widget build(BuildContext context) => PanelCard(
    padding: const EdgeInsets.all(15),
    child: Row(children: [
      Container(width: 34, height: 34, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(11)), child: Icon(icon, color: color, size: 17)),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 9, color: AltraColors.muted)),
        const SizedBox(height: 3),
        Row(children: [Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -.5)), const SizedBox(width: 8), Flexible(child: Text(note, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 8, color: color, fontWeight: FontWeight.w700)))]),
      ])),
    ]),
  );
}

class _DispatchMetric extends StatelessWidget {
  const _DispatchMetric({required this.label, required this.value, required this.detail, required this.icon, required this.color, required this.tint});
  final String label, value, detail;
  final IconData icon;
  final Color color, tint;
  @override
  Widget build(BuildContext context) => Row(children: [Container(width: 32, height: 32, decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 16)), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 9, color: AltraColors.muted)), const SizedBox(height: 3), Text(detail, style: const TextStyle(fontSize: 8, color: AltraColors.muted))])), Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -.5))]);
}

class _MapFilter extends StatelessWidget {
  const _MapFilter({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: ['All', 'Orders', 'Riders'].map((item) => GestureDetector(onTap: () => onChanged(item), child: AnimatedContainer(duration: const Duration(milliseconds: 160), margin: const EdgeInsets.only(left: 4), padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7), decoration: BoxDecoration(color: item == value ? AltraColors.ink : AltraColors.cream, borderRadius: BorderRadius.circular(8)), child: Text(item, style: TextStyle(color: item == value ? Colors.white : AltraColors.muted, fontSize: 8, fontWeight: FontWeight.w700))))).toList());
}

class _MapControl extends StatelessWidget {
  const _MapControl({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(color: Colors.white.withOpacity(.94), borderRadius: BorderRadius.circular(10), child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(10), child: SizedBox(width: 31, height: 31, child: Icon(icon, size: 16, color: AltraColors.ink))));
}

class _OrderMapPin extends StatelessWidget {
  const _OrderMapPin({required this.job, required this.selected, required this.onTap});
  final _DispatchJob job;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onTap, child: AnimatedScale(duration: const Duration(milliseconds: 180), scale: selected ? 1.12 : 1, child: Column(mainAxisSize: MainAxisSize.min, children: [Container(width: 31, height: 31, decoration: BoxDecoration(color: selected ? AltraColors.orange : Colors.white, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2), boxShadow: [BoxShadow(color: AltraColors.ink.withOpacity(.18), blurRadius: 9, offset: const Offset(0, 3))]), child: Icon(job.icon, size: 15, color: selected ? Colors.white : AltraColors.orange)), Container(width: 2, height: 7, color: AltraColors.orange), if (selected) Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4), decoration: BoxDecoration(color: AltraColors.ink, borderRadius: BorderRadius.circular(7)), child: Text(job.id, style: const TextStyle(color: Colors.white, fontSize: 7, fontWeight: FontWeight.w700)))])));
}

class _RiderMapPin extends StatelessWidget {
  const _RiderMapPin({required this.rider, required this.onTap});
  final _RiderPin rider;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Tooltip(message: '${rider.name} · ${rider.zone}', child: GestureDetector(onTap: onTap, child: Container(width: 24, height: 24, decoration: BoxDecoration(color: AltraColors.green, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2), boxShadow: [BoxShadow(color: AltraColors.green.withOpacity(.25), blurRadius: 8)]), child: const Icon(Icons.motorcycle_rounded, size: 13, color: Colors.white))));
}

class _KitchenPin extends StatelessWidget {
  const _KitchenPin();

  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, children: [Container(width: 34, height: 34, decoration: BoxDecoration(color: AltraColors.ink, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.white, width: 2), boxShadow: [BoxShadow(color: AltraColors.ink.withOpacity(.2), blurRadius: 10)]), child: const Icon(Icons.restaurant_rounded, color: Colors.white, size: 17)), const SizedBox(height: 4), Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4), decoration: BoxDecoration(color: Colors.white.withOpacity(.94), borderRadius: BorderRadius.circular(7)), child: const Text('ALTRA KITCHEN', style: TextStyle(fontSize: 7, letterSpacing: .6, fontWeight: FontWeight.w800, color: AltraColors.ink)))]);
}

class _JobListTile extends StatelessWidget {
  const _JobListTile({required this.job, required this.active, required this.onTap});
  final _DispatchJob job;
  final bool active;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap, borderRadius: BorderRadius.circular(13), child: Container(padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8), decoration: BoxDecoration(color: active ? AltraColors.paleOrange : Colors.transparent, borderRadius: BorderRadius.circular(13)), child: Row(children: [Container(width: 31, height: 31, decoration: BoxDecoration(color: active ? Colors.white : AltraColors.cream, borderRadius: BorderRadius.circular(10)), child: Icon(job.icon, size: 15, color: AltraColors.orange)), const SizedBox(width: 9), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(job.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700)), const SizedBox(height: 3), Text('${job.zone} · ${job.status}', style: const TextStyle(fontSize: 8, color: AltraColors.muted))])), Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text(job.eta, style: const TextStyle(fontSize: 9, color: AltraColors.orange, fontWeight: FontWeight.w800)), const SizedBox(height: 3), Text(job.amount, style: const TextStyle(fontSize: 7, color: AltraColors.muted))])])));
}

class _RiderListTile extends StatelessWidget {
  const _RiderListTile({required this.rider, required this.onTap});
  final _RiderPin rider;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(dense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 6), onTap: onTap, leading: const CircleAvatar(radius: 14, backgroundColor: AltraColors.paleGreen, child: Icon(Icons.motorcycle_rounded, color: AltraColors.green, size: 15)), title: Text(rider.name, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700)), subtitle: Text('Available near ${rider.zone}', style: const TextStyle(fontSize: 8, color: AltraColors.muted)), trailing: const Icon(Icons.circle, size: 6, color: AltraColors.green));
}

class _DispatchJob {
  const _DispatchJob(this.id, this.title, this.zone, this.status, this.eta, this.amount, this.point, this.icon);
  final String id, title, zone, status, eta, amount;
  final Offset point;
  final IconData icon;
}

class _RiderPin {
  const _RiderPin(this.name, this.zone, this.point);
  final String name, zone;
  final Offset point;
}

class _DarMapPainter extends CustomPainter {
  const _DarMapPainter();
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = const Color(0xFFDDEBE9));
    final land = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width * .88, 0)
      ..cubicTo(size.width * .84, size.height * .10, size.width * .92, size.height * .18, size.width * .84, size.height * .27)
      ..cubicTo(size.width * .79, size.height * .34, size.width * .75, size.height * .33, size.width * .72, size.height * .40)
      ..cubicTo(size.width * .68, size.height * .48, size.width * .79, size.height * .53, size.width * .86, size.height * .60)
      ..cubicTo(size.width * .93, size.height * .69, size.width * .84, size.height * .75, size.width * .78, size.height * .82)
      ..cubicTo(size.width * .72, size.height * .89, size.width * .82, size.height * .95, size.width * .84, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(land, Paint()..color = const Color(0xFFF3F0E9));
    canvas.save();
    canvas.clipPath(land);
    _drawPark(canvas, size, .10, .10, .20, .18);
    _drawPark(canvas, size, .16, .70, .18, .13);
    _drawPark(canvas, size, .51, .20, .10, .08);
    _drawBlocks(canvas, size);
    _drawStreets(canvas, size);
    _drawRoutes(canvas, size);
    canvas.restore();
    canvas.drawPath(land, Paint()..color = const Color(0xFF9FB9B4)..style = PaintingStyle.stroke..strokeWidth = 2);
    _drawCoastDetails(canvas, size);
  }

  void _drawPark(Canvas canvas, Size size, double x, double y, double w, double h) {
    final park = RRect.fromRectAndRadius(Rect.fromLTWH(size.width * x, size.height * y, size.width * w, size.height * h), const Radius.circular(18));
    canvas.drawRRect(park, Paint()..color = const Color(0xFFDDE9D9));
    canvas.drawRRect(park, Paint()..color = const Color(0xFFCADBCB).withOpacity(.65)..style = PaintingStyle.stroke..strokeWidth = 1);
    for (var i = 0; i < 9; i++) {
      final px = size.width * (x + .03 + (i % 3) * w / 3);
      final py = size.height * (y + .025 + (i ~/ 3) * h / 3);
      canvas.drawCircle(Offset(px, py), 2.4, Paint()..color = const Color(0xFFB5CDB7));
    }
  }

  void _drawBlocks(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFFE9E4DA).withOpacity(.85);
    for (var row = 0; row < 9; row++) {
      for (var col = 0; col < 7; col++) {
        final x = size.width * (.04 + col * .088 + (row.isOdd ? .018 : 0));
        final y = size.height * (.035 + row * .103);
        if (x > size.width * .70 || ((row + col) % 5 == 0)) continue;
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, size.width * .035, size.height * .025), const Radius.circular(2)), paint);
      }
    }
  }

  void _drawStreets(Canvas canvas, Size size) {
    final minor = Paint()..color = Colors.white.withOpacity(.88)..strokeWidth = 2.2..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    final major = Paint()..color = const Color(0xFFDFCDB6)..strokeWidth = 5..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    for (var row = 0; row < 8; row++) {
      final y = size.height * (.12 + row * .105);
      final path = Path()..moveTo(-10, y)..cubicTo(size.width * .20, y - 14, size.width * .36, y + 12, size.width * .72, y - 3);
      canvas.drawPath(path, minor);
    }
    for (var col = 0; col < 7; col++) {
      final x = size.width * (.08 + col * .095);
      final path = Path()..moveTo(x, -10)..cubicTo(x - 18, size.height * .28, x + 20, size.height * .58, x - 5, size.height + 10);
      canvas.drawPath(path, minor);
    }
    final arterialOne = Path()..moveTo(size.width * .07, size.height * .78)..cubicTo(size.width * .30, size.height * .59, size.width * .41, size.height * .48, size.width * .68, size.height * .34);
    final arterialTwo = Path()..moveTo(size.width * .24, size.height * .08)..cubicTo(size.width * .39, size.height * .30, size.width * .45, size.height * .55, size.width * .65, size.height * .91);
    canvas.drawPath(arterialOne, major);
    canvas.drawPath(arterialTwo, major);
    canvas.drawPath(arterialOne, Paint()..color = Colors.white.withOpacity(.82)..strokeWidth = 2..style = PaintingStyle.stroke);
    canvas.drawPath(arterialTwo, Paint()..color = Colors.white.withOpacity(.82)..strokeWidth = 2..style = PaintingStyle.stroke);
  }

  void _drawRoutes(Canvas canvas, Size size) {
    final route = Paint()..color = AltraColors.orange.withOpacity(.32)..strokeWidth = 2.2..style = PaintingStyle.stroke..strokeCap = StrokeCap.round;
    const points = [Offset(.69, .32), Offset(.58, .48), Offset(.34, .24), Offset(.63, .73), Offset(.38, .61)];
    for (final point in points) {
      final path = Path()
        ..moveTo(size.width * .40, size.height * .70)
        ..quadraticBezierTo(size.width * (point.dx + .02), size.height * .72, size.width * point.dx, size.height * point.dy);
      canvas.drawPath(path, route);
    }
  }

  void _drawCoastDetails(Canvas canvas, Size size) {
    final wave = Paint()..color = Colors.white.withOpacity(.42)..strokeWidth = 1.2..style = PaintingStyle.stroke;
    for (var i = 0; i < 7; i++) {
      final y = size.height * (.08 + i * .12);
      final path = Path()..moveTo(size.width * .88, y)..quadraticBezierTo(size.width * .92, y + 8, size.width * .88, y + 18);
      canvas.drawPath(path, wave);
    }
  }

  @override
  bool shouldRepaint(covariant _DarMapPainter oldDelegate) => false;
}
