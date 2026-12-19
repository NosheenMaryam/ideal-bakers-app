import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import 'config.dart';
import 'models/app_models.dart';
import 'order_tracking_screen.dart';
import 'repositories/db_repository.dart';
import 'theme.dart';
import 'utils.dart';
import 'widgets.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _phone = TextEditingController();

  String _orderType = 'Delivery'; // Delivery or Pickup
  bool _placing = false;
  bool _locating = false;
  double? _lat; // optional pin shared by the customer
  double? _lng;
  List<CartItem> _lastLines = []; // keeps the summary steady while placing

  @override
  void initState() {
    super.initState();
    _prefill();
  }

  @override
  void dispose() {
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  // Fill phone + address from the saved profile
  Future<void> _prefill() async {
    try {
      final Map<String, dynamic> p = await DbRepository.instance.getProfile();
      if (!mounted) return;
      if (_phone.text.isEmpty) _phone.text = (p['phone'] ?? '').toString();
      if (_address.text.isEmpty) {
        _address.text = (p['address'] ?? '').toString();
      }
    } catch (e) {
      debugPrint('Could not load profile: $e');
    }
  }

  int get _delivery => _orderType == 'Delivery' ? AppConfig.deliveryCharge : 0;

  // Optional: use the phone's GPS so the order map is exactly right
  Future<void> _useMyLocation() async {
    setState(() => _locating = true);
    try {
      final bool enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        if (mounted) showMsg(context, 'Please turn on Location (GPS) first');
        return;
      }
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) showMsg(context, 'Location permission was not allowed');
        return;
      }
      final Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );
      if (!mounted) return;
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
      });
      showMsg(context, 'Location saved for your order');
    } catch (e) {
      if (mounted) showMsg(context, 'Could not get your location. Try again.');
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _placeOrder() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final String phone = _phone.text.trim();
    final String address = _address.text.trim();

    setState(() => _placing = true);

    try {
      final String orderId = await DbRepository.instance.placeOrder(
        orderType: _orderType,
        address: _orderType == 'Delivery' ? address : 'Pickup from bakery',
        phone: phone,
        lat: _orderType == 'Delivery' ? _lat : null,
        lng: _orderType == 'Delivery' ? _lng : null,
      );

      // Remember phone and address for next time (not important if it fails)
      try {
        await DbRepository.instance.updateProfile(
          phone: phone,
          address: _orderType == 'Delivery' ? address : null,
        );
      } catch (e) {
        debugPrint('Could not save profile: $e');
      }

      if (!mounted) return;
      // Remove cart + checkout from the back stack, then open tracking
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => OrderTrackingScreen(orderId: orderId),
        ),
        (route) => route.isFirst,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _placing = false);
      showMsg(context, e.toString().replaceFirst('Exception: ', ''));
    }
  }

  InputDecoration _decoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: AppColors.cream,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _typeChip(String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _orderType == label,
      selectedColor: AppColors.yellow,
      onSelected: (_) => setState(() => _orderType = label),
    );
  }

  Widget _amountRow(String label, int amount, {bool big = false}) {
    final TextStyle style = TextStyle(
      fontSize: big ? 18 : 15,
      fontWeight: big ? FontWeight.bold : FontWeight.normal,
      color: big ? AppColors.maroon : Colors.black87,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: style),
          Text(amount == 0 && !big ? 'Free' : 'Rs. $amount', style: style),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CartItem>>(
      stream: DbRepository.instance.cartStream(),
      builder: (context, snapshot) {
        final List<CartItem> fresh = snapshot.data ?? [];
        if (fresh.isNotEmpty) _lastLines = fresh;
        final List<CartItem> lines = _placing ? _lastLines : fresh;

        final int subtotal = lines.fold<int>(0, (sum, l) => sum + l.lineTotal);
        final int grandTotal = subtotal + _delivery;
        final bool empty = snapshot.hasData && lines.isEmpty && !_placing;

        Widget body;
        if (snapshot.hasError) {
          body = ErrorState(error: snapshot.error);
        } else if (!snapshot.hasData) {
          body = const Center(child: CircularProgressIndicator());
        } else if (empty) {
          body = const EmptyState(
            icon: Icons.shopping_cart_outlined,
            title: 'Your cart is empty',
          );
        } else {
          body = Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SectionCard(
                  title: 'Order type',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _typeChip('Delivery'),
                          const SizedBox(width: 10),
                          _typeChip('Pickup'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule,
                            size: 18,
                            color: AppColors.maroon,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              _orderType == 'Delivery'
                                  ? 'Estimated delivery: about ${estimateMinutes(orderType: _orderType, itemCount: lines.fold<int>(0, (s, l) => s + l.quantity))} min'
                                  : 'Ready for pickup in about ${estimateMinutes(orderType: _orderType, itemCount: lines.fold<int>(0, (s, l) => s + l.quantity))} min',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.black54,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SectionCard(
                  title: _orderType == 'Delivery'
                      ? 'Delivery details'
                      : 'Contact details',
                  child: Column(
                    children: [
                      if (_orderType == 'Delivery') ...[
                        TextFormField(
                          controller: _address,
                          maxLines: 2,
                          decoration: _decoration(
                            'Delivery address',
                            Icons.location_on_outlined,
                          ),
                          validator: (v) {
                            if (_orderType != 'Delivery') return null;
                            if (v == null || v.trim().length < 8) {
                              return 'Please enter your full delivery address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: _locating ? null : _useMyLocation,
                            icon: Icon(
                              _lat == null ? Icons.my_location : Icons.check_circle,
                              size: 18,
                              color: _lat == null ? AppColors.maroon : Colors.green,
                            ),
                            label: Text(
                              _locating
                                  ? 'Getting your location...'
                                  : _lat == null
                                  ? 'Pin my location on the map (optional)'
                                  : 'Location pinned for this order',
                              style: TextStyle(
                                color: _lat == null ? AppColors.maroon : Colors.green,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        decoration: _decoration(
                          'Phone number',
                          Icons.phone_outlined,
                        ),
                        validator: (v) {
                          final String t = (v ?? '').trim();
                          if (!RegExp(r'^[0-9+\-\s]{10,15}$').hasMatch(t)) {
                            return 'Please enter a valid phone number';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                SectionCard(
                  title: 'Payment',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.payments_outlined,
                        color: AppColors.maroon,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _orderType == 'Delivery'
                              ? 'Cash on Delivery: pay Rs. $grandTotal to the rider when you receive your order.'
                              : 'Pay at Pickup: pay Rs. $grandTotal at the bakery when you collect your order.',
                        ),
                      ),
                    ],
                  ),
                ),
                SectionCard(
                  title: 'Order summary',
                  child: Column(
                    children: [
                      for (final l in lines)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text('${l.name} × ${l.quantity}'),
                              ),
                              Text('Rs. ${l.lineTotal}'),
                            ],
                          ),
                        ),
                      const Divider(),
                      _amountRow('Subtotal', subtotal),
                      _amountRow('Delivery charge', _delivery),
                      const Divider(),
                      _amountRow('Total', grandTotal, big: true),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Checkout')),
          body: body,
          bottomNavigationBar: (lines.isEmpty && !_placing)
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _placing ? null : _placeOrder,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.maroon,
                          disabledBackgroundColor: AppColors.maroon.withAlpha(
                            150,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          _placing
                              ? 'Placing order...'
                              : 'Place Order  •  Rs. $grandTotal',
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
