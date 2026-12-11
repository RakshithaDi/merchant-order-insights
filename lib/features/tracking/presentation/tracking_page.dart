import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_shell.dart';
import '../../orders/domain/order_models.dart';
import '../../orders/presentation/orders_bloc.dart';

class TrackingPage extends StatefulWidget {
  const TrackingPage({super.key, required this.orderId});

  final String orderId;

  @override
  State<TrackingPage> createState() => _TrackingPageState();
}

class _TrackingPageState extends State<TrackingPage> {
  late Future<TrackingSnapshot> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<OrdersBloc>().repository.tracking(widget.orderId);
  }

  @override
  Widget build(BuildContext context) {
    return MerchantScaffold(
      title: 'Order Tracking',
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, size: 18),
        onPressed: () => context.pop(),
      ),
      body: FutureBuilder<TrackingSnapshot>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return ErrorView(
              message: 'Unable to load tracking details.',
              onRetry: () => setState(() {
                _future = context.read<OrdersBloc>().repository.tracking(widget.orderId);
              }),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final track = snapshot.data!;
          return Column(
            children: [
              Expanded(
                child: AppConfig.hasMapsKey ? _GoogleTrackMap(track: track) : _FallbackTrackMap(track: track),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status: ${OrderStatus.label(track.status)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    const Text('Pickup, current rider position, and destination are shown on the route.'),
                    if (!AppConfig.hasMapsKey)
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text(
                          'Add a Google Maps API key with --dart-define=MAPS_API_KEY=... to use the live map.',
                          style: TextStyle(color: AppColors.muted, fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GoogleTrackMap extends StatelessWidget {
  const _GoogleTrackMap({required this.track});

  final TrackingSnapshot track;

  @override
  Widget build(BuildContext context) {
    final pickup = LatLng(track.pickupLat, track.pickupLng);
    final current = LatLng(track.currentLat, track.currentLng);
    final destination = LatLng(track.destinationLat, track.destinationLng);
    return GoogleMap(
      initialCameraPosition: CameraPosition(target: current, zoom: 12),
      markers: {
        Marker(markerId: const MarkerId('pickup'), position: pickup, infoWindow: const InfoWindow(title: 'Pickup')),
        Marker(markerId: const MarkerId('current'), position: current, infoWindow: const InfoWindow(title: 'In transit')),
        Marker(
          markerId: const MarkerId('destination'),
          position: destination,
          infoWindow: const InfoWindow(title: 'Destination'),
        ),
      },
      polylines: {
        Polyline(
          polylineId: const PolylineId('route'),
          color: AppColors.accent,
          width: 4,
          points: track.route.map((point) => LatLng(point[0], point[1])).toList(),
        ),
      },
    );
  }
}

class _FallbackTrackMap extends StatelessWidget {
  const _FallbackTrackMap({required this.track});

  final TrackingSnapshot track;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _RoutePainter(track),
      child: const SizedBox.expand(),
    );
  }
}

class _RoutePainter extends CustomPainter {
  _RoutePainter(this.track);

  final TrackingSnapshot track;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFEAF3FA));
    final points = [
      Offset(size.width * 0.2, size.height * 0.75),
      Offset(size.width * 0.48, size.height * 0.48),
      Offset(size.width * 0.78, size.height * 0.25),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.accent
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke,
    );
    _pin(canvas, points[0], AppColors.navy, 'Pickup');
    _pin(canvas, points[1], AppColors.cyan, 'Rider');
    _pin(canvas, points[2], AppColors.danger, 'Drop');
  }

  void _pin(Canvas canvas, Offset point, Color color, String label) {
    canvas.drawCircle(point, 10, Paint()..color = color);
    final painter = TextPainter(
      text: TextSpan(text: label, style: const TextStyle(color: AppColors.text, fontSize: 12)),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, point + const Offset(14, -8));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
