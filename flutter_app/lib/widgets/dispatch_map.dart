import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';
import 'dashboard_panels.dart';

/// Native Flutter/OpenStreetMap dispatch coverage for the Altra demo.
/// Order and rider coordinates are illustrative sample points, not live GPS.
class DispatchMapPanel extends StatefulWidget {
  const DispatchMapPanel({super.key});

  @override
  State<DispatchMapPanel> createState() => _DispatchMapPanelState();
}

class _DispatchMapPanelState extends State<DispatchMapPanel> {
  static const _jobs = <_DispatchJob>[
    _DispatchJob('AL-2841', 'Mishkaki platter', 'Masaki', 'Preparing', '12 min', 'TZS 28,000', LatLng(-6.7486, 39.2799)),
    _DispatchJob('AL-2840', 'Chipsi kuku', 'Oyster Bay', 'On the way', '8 min', 'TZS 19,500', LatLng(-6.7797, 39.2767)),
    _DispatchJob('AL-2839', 'Coconut curry bowl', 'Mikocheni', 'Ready', '17 min', 'TZS 24,000', LatLng(-6.7668, 39.2534)),
    _DispatchJob('AL-2838', 'Viazi karai + chai', 'Upanga', 'Preparing', '21 min', 'TZS 16,000', LatLng(-6.8029, 39.2868)),
    _DispatchJob('AL-2837', 'Mishkaki platter', 'Kariakoo', 'On the way', '6 min', 'TZS 28,000', LatLng(-6.8156, 39.2762)),
  ];
  static const _riders = <_RiderPin>[
    _RiderPin('Juma', 'Masaki', LatLng(-6.7432, 39.2870)),
    _RiderPin('Asha', 'Mikocheni', LatLng(-6.7614, 39.2476)),
    _RiderPin('Hamisi', 'Upanga', LatLng(-6.8092, 39.2940)),
    _RiderPin('Neema', 'City Centre', LatLng(-6.7970, 39.2505)),
  ];
  static const _kitchen = LatLng(-6.7980, 39.2450);
  static const _initialCenter = LatLng(-6.7820, 39.2660);

  String _filter = 'All';
  String _selectedJob = 'AL-2841';

  _DispatchJob get _activeJob => _jobs.firstWhere((job) => job.id == _selectedJob);

  @override
  Widget build(BuildContext context) {
    final isNarrow = MediaQuery.sizeOf(context).width < 900;
    final visibleJobs = _filter == 'Riders' ? const <_DispatchJob>[] : _jobs;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _summaryCards(),
      const SizedBox(height: 18),
      if (isNarrow) ...[
        _mapCard(visibleJobs),
        const SizedBox(height: 16),
        _sidePanel(visibleJobs),
      ] else
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 7, child: _mapCard(visibleJobs)),
          const SizedBox(width: 18),
          Expanded(flex: 3, child: _sidePanel(visibleJobs)),
        ]),
      const SizedBox(height: 12),
      const _MapDisclosure(),
    ]);
  }

  Widget _summaryCards() {
    final cards = [
      _SummaryData('Sample orders', '${_jobs.length.toString().padLeft(2, '0')}', 'Across five service areas', Icons.receipt_long_outlined, AltraColors.orange, AltraColors.paleOrange),
      _SummaryData('Sample riders', '${_riders.length.toString().padLeft(2, '0')}', 'Illustrative positions', Icons.delivery_dining_outlined, AltraColors.green, AltraColors.paleGreen),
      const _SummaryData('Service area', 'Dar es Salaam', 'Masaki · Mikocheni · city centre', Icons.location_city_outlined, Color(0xFF526F7B), Color(0xFFE9EFF1)),
    ];
    return LayoutBuilder(builder: (context, constraints) {
      final columns = constraints.maxWidth > 650 ? 3 : 1;
      final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
      return Wrap(spacing: 12, runSpacing: 12, children: [
        for (final data in cards) SizedBox(width: width, child: _SummaryCard(data: data)),
      ]);
    });
  }

  Widget _mapCard(List<_DispatchJob> visibleJobs) => Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AltraColors.line)),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
            child: Row(children: [
              Container(width: 34, height: 34, decoration: BoxDecoration(color: const Color(0xFFE9EFF1), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.map_outlined, color: Color(0xFF526F7B), size: 18)),
              const SizedBox(width: 11),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Dar es Salaam dispatch', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AltraColors.ink)),
                SizedBox(height: 3),
                Text('Neighbourhood coverage · sample records', style: TextStyle(fontSize: 9, color: AltraColors.muted)),
              ])),
              _MapFilter(value: _filter, onChanged: (value) => setState(() => _filter = value)),
            ]),
          ),
          _mapCanvas(visibleJobs),
          _mapLegend(),
        ]),
      );

  Widget _mapCanvas(List<_DispatchJob> visibleJobs) => SizedBox(
        height: 430,
        width: double.infinity,
        child: ClipRect(child: FlutterMap(
          options: const MapOptions(
            initialCenter: _initialCenter,
            initialZoom: 12.6,
            minZoom: 11,
            maxZoom: 18,
            interactionOptions: InteractionOptions(flags: InteractiveFlag.drag | InteractiveFlag.pinchZoom | InteractiveFlag.doubleTapZoom | InteractiveFlag.scrollWheelZoom),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'tz.co.altra.altra_admin',
              maxNativeZoom: 19,
              maxZoom: 19,
            ),
            MarkerLayer(markers: [
              for (final zone in _zones) Marker(
                point: zone.point,
                width: 104,
                height: 22,
                alignment: Alignment.center,
                child: IgnorePointer(child: _ZoneLabel(zone.name)),
              ),
              Marker(point: _kitchen, width: 34, height: 36, alignment: Alignment.center, child: const _KitchenMarker()),
              if (_filter != 'Riders')
                for (final job in visibleJobs) Marker(
                  point: job.point,
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  child: _OrderMapPin(job: job, selected: _selectedJob == job.id, onTap: () => setState(() => _selectedJob = job.id)),
                ),
              if (_filter != 'Orders')
                for (final rider in _riders) Marker(
                  point: rider.point,
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  child: _RiderMapPin(rider: rider, onTap: () => _showRider(rider)),
                ),
            ]),
            RichAttributionWidget(
              alignment: AttributionAlignment.bottomRight,
              showFlutterMapAttribution: false,
              attributions: [
                TextSourceAttribution('© OpenStreetMap contributors', onTap: _openMapCredits),
              ],
            ),
          ],
        )),
      );

  Future<void> _openMapCredits() async {
    await launchUrl(Uri.parse('https://www.openstreetmap.org/copyright'), mode: LaunchMode.externalApplication);
  }

  Widget _mapLegend() => Padding(
        padding: const EdgeInsets.fromLTRB(17, 12, 17, 13),
        child: Wrap(spacing: 18, runSpacing: 8, children: const [
          _LegendItem(color: AltraColors.orange, label: 'Sample order'),
          _LegendItem(color: AltraColors.green, label: 'Sample rider'),
          _LegendItem(color: Color(0xFF303B3A), label: 'Restaurant'),
        ]),
      );

  Widget _sidePanel(List<_DispatchJob> visibleJobs) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        PanelCard(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Dispatch overview', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
          const SizedBox(height: 3),
          const Text('Illustrative sample records', style: TextStyle(fontSize: 9, color: AltraColors.muted)),
          const SizedBox(height: 16),
          _OverviewLine(label: 'Orders in this view', value: '${visibleJobs.length}', icon: Icons.receipt_long_outlined, color: AltraColors.orange),
          const Divider(height: 20),
          _OverviewLine(label: 'Riders in this view', value: _filter == 'Orders' ? '0' : '${_riders.length}', icon: Icons.delivery_dining_outlined, color: AltraColors.green),
          const Divider(height: 20),
          const _OverviewLine(label: 'Service areas', value: '5', icon: Icons.location_on_outlined, color: Color(0xFF526F7B)),
        ])),
        const SizedBox(height: 14),
        if (_filter != 'Riders') ...[
          PanelCard(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const Expanded(child: Text('Selected sample order', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800))), _StatusLabel(status: _activeJob.status)]),
            const SizedBox(height: 11),
            Text(_activeJob.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${_activeJob.id}  /  ${_activeJob.zone}', style: const TextStyle(fontSize: 9, color: AltraColors.muted)),
            const Divider(height: 22),
            Row(children: [
              const Icon(Icons.schedule_outlined, size: 14, color: AltraColors.muted),
              const SizedBox(width: 6),
              Text('Indicative ETA  ${_activeJob.eta}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700)),
              const Spacer(),
              Text(_activeJob.amount, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
            ]),
          ])),
          const SizedBox(height: 14),
        ],
        PanelCard(padding: const EdgeInsets.fromLTRB(16, 15, 16, 8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Expanded(child: Text('Sample dispatch queue', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),), Text(_filter == 'Riders' ? '${_riders.length} riders' : '${visibleJobs.length} orders', style: const TextStyle(fontSize: 8, color: AltraColors.muted))]),
          const SizedBox(height: 8),
          if (_filter == 'Riders')
            for (final rider in _riders) _RiderListTile(rider: rider, onTap: () => _showRider(rider))
          else if (visibleJobs.isEmpty)
            const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('No sample orders in this view.', style: TextStyle(fontSize: 9, color: AltraColors.muted)))
          else
            for (final job in visibleJobs) _JobListTile(job: job, active: job.id == _selectedJob, onTap: () => setState(() => _selectedJob = job.id)),
        ])),
      ]);

  void _showRider(_RiderPin rider) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${rider.name} · sample position near ${rider.zone}'),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(seconds: 2),
    ));
  }
}

const _zones = <_MapZone>[
  _MapZone('Mikocheni', LatLng(-6.7625, 39.2600)),
  _MapZone('Masaki', LatLng(-6.7460, 39.2870)),
  _MapZone('Oyster Bay', LatLng(-6.7810, 39.2815)),
  _MapZone('Upanga', LatLng(-6.8055, 39.2920)),
  _MapZone('Kariakoo', LatLng(-6.8150, 39.2770)),
  _MapZone('City Centre', LatLng(-6.7988, 39.2490)),
];

class _MapZone {
  const _MapZone(this.name, this.point);
  final String name;
  final LatLng point;
}

class _MapDisclosure extends StatelessWidget {
  const _MapDisclosure();
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
        decoration: BoxDecoration(color: const Color(0xFFF4F5F2), borderRadius: BorderRadius.circular(9), border: Border.all(color: const Color(0xFFE5E8E3))),
        child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.info_outline_rounded, size: 14, color: Color(0xFF697873)),
          SizedBox(width: 8),
          Expanded(child: Text('Map tiles show real street geography from OpenStreetMap. Order and rider pins are sample locations only—not live GPS, verified dispatch coordinates or turn-by-turn routes.', style: TextStyle(fontSize: 9, height: 1.45, color: Color(0xFF626C68)))),
        ]),
      );
}

class _SummaryData {
  const _SummaryData(this.label, this.value, this.detail, this.icon, this.color, this.tint);
  final String label, value, detail;
  final IconData icon;
  final Color color, tint;
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.data});
  final _SummaryData data;
  @override
  Widget build(BuildContext context) => PanelCard(padding: const EdgeInsets.all(15), child: Row(children: [
        Container(width: 34, height: 34, decoration: BoxDecoration(color: data.tint, borderRadius: BorderRadius.circular(10)), child: Icon(data.icon, color: data.color, size: 17)),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(data.label, style: const TextStyle(fontSize: 9, color: AltraColors.muted)),
          const SizedBox(height: 3),
          FittedBox(alignment: Alignment.centerLeft, fit: BoxFit.scaleDown, child: Text(data.value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AltraColors.ink))),
          const SizedBox(height: 2),
          Text(data.detail, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 8, color: AltraColors.muted)),
        ])),
      ]));
}

class _OverviewLine extends StatelessWidget {
  const _OverviewLine({required this.label, required this.value, required this.icon, required this.color});
  final String label, value;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 9),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 9, color: AltraColors.muted))),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AltraColors.ink)),
      ]);
}

class _StatusLabel extends StatelessWidget {
  const _StatusLabel({required this.status});
  final String status;
  @override
  Widget build(BuildContext context) {
    final ready = status == 'Ready';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(color: ready ? AltraColors.paleGreen : AltraColors.paleOrange, borderRadius: BorderRadius.circular(6)),
      child: Text(status.toUpperCase(), style: TextStyle(fontSize: 7, letterSpacing: .5, fontWeight: FontWeight.w800, color: ready ? AltraColors.green : AltraColors.orange)),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 9, height: 9, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 8, color: AltraColors.muted, fontWeight: FontWeight.w600)),
      ]);
}

class _MapFilter extends StatelessWidget {
  const _MapFilter({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: const Color(0xFFF2F3F0), borderRadius: BorderRadius.circular(8)),
        child: Row(mainAxisSize: MainAxisSize.min, children: ['All', 'Orders', 'Riders'].map((item) => GestureDetector(
          onTap: () => onChanged(item),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
            decoration: BoxDecoration(color: item == value ? Colors.white : Colors.transparent, borderRadius: BorderRadius.circular(6), boxShadow: item == value ? const [BoxShadow(color: Color(0x10000000), blurRadius: 3, offset: Offset(0, 1))] : null),
            child: Text(item, style: TextStyle(color: item == value ? AltraColors.ink : AltraColors.muted, fontSize: 8, fontWeight: item == value ? FontWeight.w700 : FontWeight.w500)),
          ),
        )).toList()),
      );
}

class _ZoneLabel extends StatelessWidget {
  const _ZoneLabel(this.name);
  final String name;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(color: const Color(0xF7FFFFFF), borderRadius: BorderRadius.circular(4), border: Border.all(color: const Color(0x1A303B3A))),
        child: Text(name, maxLines: 1, style: const TextStyle(fontSize: 8, color: Color(0xFF48544F), fontWeight: FontWeight.w700)),
      );
}

class _KitchenMarker extends StatelessWidget {
  const _KitchenMarker();
  @override
  Widget build(BuildContext context) => Container(
        width: 29,
        height: 29,
        decoration: BoxDecoration(color: const Color(0xFF303B3A), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white, width: 2), boxShadow: const [BoxShadow(color: Color(0x30000000), blurRadius: 6, offset: Offset(0, 2))]),
        child: const Icon(Icons.storefront_outlined, size: 14, color: Colors.white),
      );
}

class _OrderMapPin extends StatelessWidget {
  const _OrderMapPin({required this.job, required this.selected, required this.onTap});
  final _DispatchJob job;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Tooltip(
        message: '${job.id} · ${job.zone} · ${job.status}',
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: selected ? AltraColors.orange : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: selected ? Colors.white : AltraColors.orange, width: selected ? 3 : 2),
              boxShadow: [BoxShadow(color: const Color(0xFF26312C).withOpacity(.18), blurRadius: selected ? 9 : 5, offset: const Offset(0, 2))],
            ),
            alignment: Alignment.center,
            child: Text(job.id.substring(job.id.length - 1), style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: selected ? Colors.white : AltraColors.orange)),
          ),
        ),
      );
}

class _RiderMapPin extends StatelessWidget {
  const _RiderMapPin({required this.rider, required this.onTap});
  final _RiderPin rider;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Tooltip(
        message: '${rider.name} · sample position · ${rider.zone}',
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(color: AltraColors.green, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2), boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 5, offset: Offset(0, 2))]),
            child: const Icon(Icons.delivery_dining_rounded, size: 11, color: Colors.white),
          ),
        ),
      );
}

class _JobListTile extends StatelessWidget {
  const _JobListTile({required this.job, required this.active, required this.onTap});
  final _DispatchJob job;
  final bool active;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
        color: active ? const Color(0xFFF7F4EF) : Colors.transparent,
        child: InkWell(onTap: onTap, child: Padding(padding: const EdgeInsets.symmetric(vertical: 9), child: Row(children: [
          Container(width: 28, height: 28, alignment: Alignment.center, decoration: BoxDecoration(color: active ? AltraColors.paleOrange : const Color(0xFFF2F3F0), borderRadius: BorderRadius.circular(7)), child: Text(job.id.substring(job.id.length - 1), style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: active ? AltraColors.orange : AltraColors.muted))),
          const SizedBox(width: 9),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(job.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AltraColors.ink)),
            const SizedBox(height: 3),
            Text('${job.id} · ${job.zone}', style: const TextStyle(fontSize: 8, color: AltraColors.muted)),
          ])),
          const SizedBox(width: 5),
          Text(job.eta, style: const TextStyle(fontSize: 8, color: AltraColors.muted, fontWeight: FontWeight.w700)),
        ]))),
      );
}

class _RiderListTile extends StatelessWidget {
  const _RiderListTile({required this.rider, required this.onTap});
  final _RiderPin rider;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 4),
        onTap: onTap,
        leading: const CircleAvatar(radius: 14, backgroundColor: AltraColors.paleGreen, child: Icon(Icons.delivery_dining_rounded, color: AltraColors.green, size: 14)),
        title: Text(rider.name, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700)),
        subtitle: Text('Sample location · ${rider.zone}', style: const TextStyle(fontSize: 8, color: AltraColors.muted)),
      );
}

class _DispatchJob {
  const _DispatchJob(this.id, this.title, this.zone, this.status, this.eta, this.amount, this.point);
  final String id, title, zone, status, eta, amount;
  final LatLng point;
}

class _RiderPin {
  const _RiderPin(this.name, this.zone, this.point);
  final String name, zone;
  final LatLng point;
}
