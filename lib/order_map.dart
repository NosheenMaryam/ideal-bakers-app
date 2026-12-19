import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'config.dart';
import 'models/app_models.dart';
import 'theme.dart';

// Order tracking map. It uses OpenStreetMap, so NO Google Maps key and no
// payment is needed. The delivery address is turned into a point on the map
// with the free Nominatim search. If the address cannot be found, a friendly
// message is shown instead of the map.
class OrderMapCard extends StatefulWidget {
  final OrderModel order;

  const OrderMapCard({super.key, required this.order});

  @override
  State<OrderMapCard> createState() => _OrderMapCardState();
}

class _OrderMapCardState extends State<OrderMapCard> {
  late Future<LatLng?> _customerPoint;

  static const LatLng _unset = LatLng(0, 0);
  LatLng? get _bakery {
    if (AppConfig.bakeryLat == 0 && AppConfig.bakeryLng == 0) return null;
    return const LatLng(AppConfig.bakeryLat, AppConfig.bakeryLng);
  }

  bool get _isDelivery => widget.order.orderType == 'Delivery';

  @override
  void initState() {
    super.initState();
    // 1) the pin the customer shared, 2) the address text, 3) nothing
    if (!_isDelivery) {
      _customerPoint = Future<LatLng?>.value(null);
    } else if (widget.order.lat != 0 || widget.order.lng != 0) {
      _customerPoint = Future<LatLng?>.value(
        LatLng(widget.order.lat, widget.order.lng),
      );
    } else {
      _customerPoint = _geocode(widget.order.address);
    }
  }

  // Address text -> point. Tries the full address, then shorter versions.
  Future<LatLng?> _geocode(String address) async {
    final List<String> parts = address
        .split(RegExp(r'[,\n]'))
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    for (int skip = 0; skip < parts.length && skip < 3; skip++) {
      final String q = '${parts.sublist(skip).join(', ')}, ${AppConfig.city}, Pakistan';
      try {
        final Uri uri = Uri.https('nominatim.openstreetmap.org', '/search', {
          'format': 'json',
          'limit': '1',
          'countrycodes': 'pk',
          'q': q,
        });
        final http.Response r = await http
            .get(uri, headers: {'User-Agent': 'IdealBakersApp/1.0'})
            .timeout(const Duration(seconds: 8));
        if (r.statusCode != 200) continue;
        final List<dynamic> list = jsonDecode(r.body) as List<dynamic>;
        if (list.isNotEmpty) {
          final Map<String, dynamic> m = list.first as Map<String, dynamic>;
          final double? lat = double.tryParse('${m['lat']}');
          final double? lon = double.tryParse('${m['lon']}');
          if (lat != null && lon != null) return LatLng(lat, lon);
        }
      } catch (_) {
        // try the next, shorter address
      }
    }
    // Not found: show the middle of the city instead of an error
    _approximate = true;
    return const LatLng(AppConfig.cityLat, AppConfig.cityLng);
  }

  bool _approximate = false;

  // Where the rider pin is on the line bakery -> customer
  double _progress(String status) {
    switch (status) {
      case 'Out for Delivery':
        return 0.6;
      case 'Delivered':
        return 1;
      default:
        return 0;
    }
  }

  double _zoomFor(LatLng a, LatLng b) {
    final double km = const Distance().as(LengthUnit.Kilometer, a, b);
    if (km < 1) return 15;
    if (km < 3) return 14;
    if (km < 8) return 13;
    if (km < 20) return 12;
    if (km < 50) return 10.5;
    return 9;
  }

  Widget _pin(IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: const [BoxShadow(blurRadius: 4, color: Colors.black26)],
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }

  Widget _message(String text) {
    return Container(
      height: 120,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      color: AppColors.ivory,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.black54),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final OrderModel order = widget.order;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Row(
              children: [
                const Icon(Icons.map_outlined, color: AppColors.maroon),
                const SizedBox(width: 8),
                Text(
                  _isDelivery ? 'Delivery route' : 'Pickup location',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          FutureBuilder<LatLng?>(
            future: _customerPoint,
            builder: (context, snap) {
              if (_isDelivery && snap.connectionState != ConnectionState.done) {
                return const SizedBox(
                  height: 220,
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final LatLng? bakery = _bakery;
              final LatLng? customer = snap.data;

              if (!_isDelivery && bakery == null) {
                return _message(
                  'Pick up your order from ${AppConfig.bakeryName}. Call ${AppConfig.bakeryPhone} for directions.',
                );
              }
              if (_isDelivery && customer == null && bakery == null) {
                return _message(
                  'We could not find your address on the map, but your order status above is always live.',
                );
              }

              // Address not found: show the bakery instead of an empty map
              final LatLng target = customer ?? bakery!;
              final LatLng center = (_isDelivery && bakery != null && customer != null)
                  ? LatLng(
                      (bakery.latitude + target.latitude) / 2,
                      (bakery.longitude + target.longitude) / 2,
                    )
                  : target;
              final double zoom = (_isDelivery && bakery != null && customer != null)
                  ? _zoomFor(bakery, target)
                  : 15;

              LatLng? rider;
              if (_isDelivery &&
                  bakery != null &&
                  customer != null &&
                  order.status == 'Out for Delivery') {
                final double p = _progress(order.status);
                rider = LatLng(
                  bakery.latitude + (target.latitude - bakery.latitude) * p,
                  bakery.longitude + (target.longitude - bakery.longitude) * p,
                );
              }

              return SizedBox(
                height: 220,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: center == _unset ? target : center,
                    initialZoom: zoom,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.drag | InteractiveFlag.pinchZoom,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.idealapp',
                    ),
                    if (_isDelivery && bakery != null && customer != null)
                      PolylineLayer(
                        polylines: [
                          Polyline(
                            points: [bakery, target],
                            strokeWidth: 4,
                            color: AppColors.maroon.withAlpha(180),
                          ),
                        ],
                      ),
                    MarkerLayer(
                      markers: [
                        if (bakery != null)
                          Marker(
                            point: bakery,
                            width: 38,
                            height: 38,
                            child: _pin(Icons.store, AppColors.maroon),
                          ),
                        if (customer != null)
                          Marker(
                            point: customer,
                            width: 38,
                            height: 38,
                            child: _pin(Icons.home, Colors.green),
                          ),
                        if (rider != null)
                          Marker(
                            point: rider,
                            width: 38,
                            height: 38,
                            child: _pin(Icons.delivery_dining, Colors.blue),
                          ),
                      ],
                    ),
                    const RichAttributionWidget(
                      attributions: [TextSourceAttribution('© OpenStreetMap')],
                    ),
                  ],
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Text(
              _isDelivery
                  ? (_approximate ? 'We could not find the exact house, so the pin shows ${AppConfig.city}. The bakery will use your written address. ' : '') + 'Home pin: your delivery location. The rider pin shows the approximate route when your order is on the way.'
                  : 'Collect your order from the bakery pin.',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }
}
