import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Launches external Maps app with the given search query or address.
Future<void> openInMaps(BuildContext context, String query) async {
  final uri = Uri.parse(
    'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(query)}',
  );
  final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not open maps for $query')),
    );
  }
}

class MapPinData {
  final String label;
  final String title;
  final LatLng position;
  const MapPinData({
    required this.label,
    required this.title,
    required this.position,
  });
}

/// Real interactive OpenStreetMap widget with pan/zoom, tappable markers,
/// zoom controls, and an Open in Maps button.
class InteractiveMapPreview extends StatefulWidget {
  final double height;
  final String query;
  final LatLng center;
  final List<MapPinData> mapPins;
  final List<Widget> pins;

  const InteractiveMapPreview({
    super.key,
    required this.height,
    required this.query,
    this.center = const LatLng(43.5890, -79.6441),
    this.mapPins = const [],
    this.pins = const [],
  });

  @override
  State<InteractiveMapPreview> createState() => _InteractiveMapPreviewState();
}

class _InteractiveMapPreviewState extends State<InteractiveMapPreview> {
  final MapController _controller = MapController();
  double _zoom = 13.5;
  String? _selectedTitle;

  bool get _isWidgetTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  List<MapPinData> get _effectivePins => widget.mapPins.isNotEmpty
      ? widget.mapPins
      : [
          MapPinData(
            label: '1',
            title: widget.query,
            position: widget.center,
          ),
        ];

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: widget.height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFFE5ECE9),
          border: Border.all(color: AppColors.divider),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            FlutterMap(
              mapController: _controller,
              options: MapOptions(
                initialCenter: widget.center,
                initialZoom: _zoom,
                minZoom: 10,
                maxZoom: 18,
                interactionOptions: const InteractionOptions(
                  flags: InteractiveFlag.all,
                ),
                onPositionChanged: (pos, _) {
                  _zoom = pos.zoom;
                },
              ),
              children: [
                if (!_isWidgetTest)
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.experiaco.settle_app',
                  ),
                MarkerLayer(
                  markers: _effectivePins
                      .map(
                        (pin) => Marker(
                          point: pin.position,
                          width: 38,
                          height: 38,
                          child: GestureDetector(
                            onTap: () {
                              setState(() => _selectedTitle = pin.title);
                              _controller.move(pin.position, _zoom);
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: _selectedTitle == pin.title
                                    ? AppColors.secondary
                                    : AppColors.primary,
                                shape: BoxShape.circle,
                                border:
                                    Border.all(color: Colors.white, width: 2.5),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x33000000),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                pin.label,
                                style: const TextStyle(
                                  fontFamily: AppTypography.fontBody,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
            if (_selectedTitle != null)
              Positioned(
                left: 10,
                right: 60,
                top: 10,
                child: Material(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(12),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    child: Text(
                      _selectedTitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.caption1.copyWith(
                        color: AppColors.mainFont,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              right: 10,
              top: 10,
              child: Column(
                children: [
                  _MapCtrlBtn(
                    icon: Icons.add_rounded,
                    onTap: () {
                      _zoom = (_zoom + 1).clamp(10, 18);
                      _controller.move(_controller.camera.center, _zoom);
                    },
                  ),
                  const SizedBox(height: 6),
                  _MapCtrlBtn(
                    icon: Icons.remove_rounded,
                    onTap: () {
                      _zoom = (_zoom - 1).clamp(10, 18);
                      _controller.move(_controller.camera.center, _zoom);
                    },
                  ),
                  const SizedBox(height: 6),
                  _MapCtrlBtn(
                    icon: Icons.my_location_rounded,
                    onTap: () {
                      _zoom = 13.5;
                      _controller.move(widget.center, _zoom);
                    },
                  ),
                ],
              ),
            ),
            Positioned(
              right: 10,
              bottom: 10,
              child: Material(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: () =>
                      openInMaps(context, _selectedTitle ?? widget.query),
                  borderRadius: BorderRadius.circular(999),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.near_me_rounded,
                            size: 14, color: Colors.white),
                        SizedBox(width: 4),
                        Text(
                          'Open in Maps',
                          style: TextStyle(
                            fontFamily: AppTypography.fontBody,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapCtrlBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _MapCtrlBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.94),
      shape: const CircleBorder(),
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(icon, size: 18, color: AppColors.mainFont),
        ),
      ),
    );
  }
}
