import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

const _tiles = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
const _agent = 'com.wsla.app';

/// دبوس وصلة: مشبك ورق داخل قطرة بنفسجية.
class BrandPin extends StatelessWidget {
  final double size;
  const BrandPin({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.25,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Icon(Icons.location_on, size: size * 1.25, color: W.purple),
          Positioned(
            top: size * 0.22,
            child: Container(
              width: size * 0.5,
              height: size * 0.5,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              padding: EdgeInsets.all(size * 0.06),
              child: const CustomPaint(painter: _ClipPainter()),
            ),
          ),
        ],
      ),
    );
  }
}

class _ClipPainter extends CustomPainter {
  const _ClipPainter();
  @override
  void paint(Canvas canvas, Size size) => drawShape(canvas, Shape.paperclip, size.shortestSide, W.yellow, stroke: 0.11);
  @override
  bool shouldRepaint(_ClipPainter oldDelegate) => false;
}

/// تحديد موقع الإيفنت بدقة: المستخدم يحرّك الخريطة والدبوس ثابت في المنتصف.
/// ترجع [Place] عند التأكيد.
class MapPickerScreen extends StatefulWidget {
  final Place? initial;
  const MapPickerScreen({super.key, this.initial});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  final _map = MapController();
  final _label = TextEditingController();
  late LatLng _center;
  bool _lifted = false;
  Timer? _drop;

  @override
  void initState() {
    super.initState();
    _center = widget.initial?.point ?? cities.first.point;
    _label.text = widget.initial?.label ?? '';
  }

  @override
  void dispose() {
    _drop?.cancel();
    super.dispose();
  }

  void _goTo(City c) {
    _map.move(c.point, 12);
    setState(() => _center = c.point);
    _bounce();
  }

  void _bounce() {
    setState(() => _lifted = true);
    _drop?.cancel();
    _drop = Timer(const Duration(milliseconds: 280), () {
      if (!mounted) return;
      setState(() => _lifted = false);
      HapticFeedback.lightImpact();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99)),
          child: const Text('حدّد موقع الإيفنت'),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                FlutterMap(
                  mapController: _map,
                  options: MapOptions(
                    initialCenter: _center,
                    initialZoom: widget.initial == null ? 11 : 15,
                    onPositionChanged: (camera, hasGesture) {
                      if (!hasGesture || !mounted) return;
                      setState(() {
                        _center = camera.center;
                        _lifted = true;
                      });
                      _drop?.cancel();
                      _drop = Timer(const Duration(milliseconds: 260), () {
                        if (!mounted) return;
                        setState(() => _lifted = false);
                        HapticFeedback.lightImpact();
                      });
                    },
                  ),
                  children: [TileLayer(urlTemplate: _tiles, userAgentPackageName: _agent)],
                ),
                // ظل الدبوس يتمدد لما يرتفع
                IgnorePointer(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: _lifted ? 26 : 14,
                    height: _lifted ? 8 : 6,
                    decoration: BoxDecoration(
                      color: W.ink.withValues(alpha: _lifted ? 0.18 : 0.35),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                // الدبوس: رأسه السفلي على مركز الخريطة بالضبط، ويرتفع أثناء السحب
                IgnorePointer(
                  child: AnimatedSlide(
                    duration: Duration(milliseconds: _lifted ? 160 : 520),
                    curve: _lifted ? Curves.easeOut : Curves.elasticOut,
                    offset: Offset(0, _lifted ? -0.75 : -0.5),
                    child: const BrandPin(size: 56),
                  ),
                ),
                Positioned(
                  top: MediaQuery.paddingOf(context).top + kToolbarHeight + 6,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      SizedBox(
                        height: 48,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: [
                            for (final (i, c) in cities.indexed)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(end: 8),
                                child: Reveal(
                                  index: i,
                                  dy: 10,
                                  child: ActionChip(
                                    avatar: const Icon(Icons.location_city_rounded, size: 16, color: W.purple),
                                    label: Text(c.name),
                                    onPressed: () => _goTo(c),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Reveal(
                          index: 2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(color: W.yellow, borderRadius: BorderRadius.circular(18)),
                            child: const Row(
                              children: [
                                Icon(Icons.pan_tool_alt_rounded, size: 20, color: W.ink),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'حرّك الخريطة وقرّبها حتى يصير الدبوس على مدخل الموقع بالضبط',
                                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: W.ink),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: W.tealSoft, borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.my_location_rounded, color: W.teal, size: 22),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: Text(
                                nearestCity(_center),
                                key: ValueKey(nearestCity(_center)),
                                style: T.h2.copyWith(fontSize: 17),
                              ),
                            ),
                            Text(
                              '${_center.latitude.toStringAsFixed(5)}, ${_center.longitude.toStringAsFixed(5)}',
                              style: T.small,
                              textDirection: TextDirection.ltr,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _label,
                    decoration: const InputDecoration(
                      fillColor: W.greySoft,
                      hintText: 'وصف المكان (اختياري): القاعة، البوابة، الدور…',
                    ),
                  ),
                  const SizedBox(height: 12),
                  PrimaryButton(
                    'تأكيد الموقع',
                    icon: Icons.check_rounded,
                    onPressed: () => Navigator.of(context).pop(Place(_map.camera.center, _label.text.trim())),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// خريطة مصغّرة غير تفاعلية تعرض دبوس الموقع.
class MiniMap extends StatelessWidget {
  final Place place;
  final double height;
  const MiniMap(this.place, {super.key, this.height = 150});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(bottom: 6),
      decoration: BoxDecoration(color: W.lavender, borderRadius: BorderRadius.circular(24)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: SizedBox(
          height: height,
          child: FlutterMap(
            key: ValueKey(place.coords),
            options: MapOptions(
              initialCenter: place.point,
              initialZoom: 14,
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
            ),
            children: [
              TileLayer(urlTemplate: _tiles, userAgentPackageName: _agent),
              MarkerLayer(
                markers: [
                  Marker(
                    point: place.point,
                    width: 44,
                    height: 110,
                    child: const Align(
                      alignment: Alignment.topCenter,
                      child: Pop(delayMs: 300, child: BrandPin(size: 44)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
