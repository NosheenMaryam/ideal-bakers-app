import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'cake_requests_screen.dart';
import 'repositories/db_repository.dart';
import 'theme.dart';
import 'utils.dart';

class CustomCakeScreen extends StatefulWidget {
  // true: after sending, open "My Cake Requests".
  // false: just go back (used when we came from My Cake Requests).
  final bool openRequestsAfter;

  const CustomCakeScreen({super.key, this.openRequestsAfter = true});

  @override
  State<CustomCakeScreen> createState() => _CustomCakeScreenState();
}

class _CustomCakeScreenState extends State<CustomCakeScreen> {
  // Options for the chips (change them here)
  static const List<String> _flavors = [
    'Chocolate',
    'Vanilla',
    'Black Forest',
    'Strawberry',
    'Pineapple',
    'Red Velvet',
  ];
  static const List<String> _sizes = [
    '1 Pound',
    '2 Pound',
    '3 Pound',
    '5 Pound',
  ];
  static const List<String> _shapes = ['Round', 'Square', 'Heart', 'Tiered'];
  static const List<String> _receive = ['Pickup', 'Delivery'];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _message = TextEditingController();
  final TextEditingController _details = TextEditingController();
  final TextEditingController _address = TextEditingController();

  String _flavor = _flavors.first;
  String _size = _sizes.first;
  String _shape = _shapes.first;
  Uint8List? _imageBytes;
  DateTime? _neededDate;
  String _fulfillment = 'Pickup'; // how the customer wants to get the cake
  TimeOfDay? _pickupTime;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(
      text: FirebaseAuth.instance.currentUser?.displayName ?? '',
    );
    _prefillPhone();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _message.dispose();
    _details.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _prefillPhone() async {
    try {
      final p = await DbRepository.instance.getProfile();
      if (!mounted) return;
      if (_phone.text.isEmpty) _phone.text = (p['phone'] ?? '').toString();
      if (_address.text.isEmpty) _address.text = (p['address'] ?? '').toString();
    } catch (e) {
      debugPrint('Could not load profile: $e');
    }
  }

  // Pick a picture from the gallery. It is made small so it can be
  // saved inside Firestore (works on Android and Chrome).
  Future<void> _pickImage() async {
    try {
      final XFile? picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 60,
        maxWidth: 800,
        maxHeight: 800,
      );
      if (picked == null) return;
      final Uint8List bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() => _imageBytes = bytes);
    } catch (e) {
      if (mounted) showMsg(context, 'Could not open the gallery: $e');
    }
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? d = await showDatePicker(
      context: context,
      initialDate: _neededDate ?? now.add(const Duration(days: 2)),
      firstDate: now.add(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (d != null) setState(() => _neededDate = d);
  }

  Future<void> _pickTime() async {
    final TimeOfDay? t = await showTimePicker(
      context: context,
      initialTime: _pickupTime ?? const TimeOfDay(hour: 17, minute: 0),
    );
    if (t != null) setState(() => _pickupTime = t);
  }

  // CREATE: save the request in Firestore
  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_neededDate == null) {
      showMsg(context, 'Please choose the date you need the cake');
      return;
    }

    if (_fulfillment == 'Delivery' && _address.text.trim().length < 6) {
      showMsg(context, 'Please enter the delivery address');
      return;
    }

    String imageBase64 = '';
    if (_imageBytes != null) {
      imageBase64 = base64Encode(_imageBytes!);
      // A Firestore document can hold about 1 MB, so keep the picture small
      if (imageBase64.length > 700000) {
        showMsg(
          context,
          'This picture is too big. Please choose a smaller one.',
        );
        return;
      }
    }

    FocusScope.of(context).unfocus();
    setState(() => _saving = true);

    try {
      await DbRepository.instance.addCakeRequest(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        flavor: _flavor,
        size: _size,
        shape: _shape,
        message: _message.text.trim(),
        details: _details.text.trim(),
        imageBase64: imageBase64,
        neededDate: _neededDate!.toIso8601String(),
        fulfillment: _fulfillment,
        pickupTime: _pickupTime == null ? '' : _pickupTime!.format(context),
        address: _fulfillment == 'Delivery' ? _address.text.trim() : '',
      );

      if (!mounted) return;
      showMsg(context, 'Request sent! The bakery will confirm the price.');
      if (widget.openRequestsAfter) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const CakeRequestsScreen()),
        );
      } else {
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMsg(context, 'Could not send request: $e');
    }
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    );
  }

  InputDecoration _decoration(String hint, IconData? icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      fillColor: AppColors.ivory,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _chips(
    List<String> options,
    String selected,
    ValueChanged<String> onPick,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final o in options)
          ChoiceChip(
            label: Text(o),
            selected: selected == o,
            selectedColor: AppColors.yellow,
            onSelected: (_) => onPick(o),
          ),
      ],
    );
  }

  ButtonStyle get _outlineStyle => OutlinedButton.styleFrom(
    foregroundColor: AppColors.maroon,
    side: const BorderSide(color: Colors.black45),
    shape: const StadiumBorder(),
    padding: const EdgeInsets.symmetric(vertical: 14),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Customize Your Cake')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: _decoration('Your name', Icons.person_outline),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Please enter your name'
                      : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: _decoration('Phone number', Icons.phone_outlined),
                  validator: (v) {
                    if (!RegExp(r'^[0-9+\-\s]{10,15}$')
                        .hasMatch((v ?? '').trim())) {
                      return 'Please enter a valid phone number';
                    }
                    return null;
                  },
                ),
                _label('Flavor'),
                _chips(_flavors, _flavor, (v) => setState(() => _flavor = v)),
                _label('Size'),
                _chips(_sizes, _size, (v) => setState(() => _size = v)),
                _label('Shape'),
                _chips(_shapes, _shape, (v) => setState(() => _shape = v)),
                _label('Message on cake (optional)'),
                TextFormField(
                  controller: _message,
                  decoration: _decoration(
                    'e.g. Happy Birthday Ali',
                    Icons.edit_outlined,
                  ),
                ),
                _label('Design details'),
                TextFormField(
                  controller: _details,
                  maxLines: 5,
                  decoration: _decoration(
                    'Colors, theme, decorations, anything we should know',
                    null,
                  ),
                ),
                _label('Reference picture (optional)'),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _pickImage,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(
                      _imageBytes == null
                          ? 'Attach a picture'
                          : 'Change picture',
                    ),
                    style: _outlineStyle,
                  ),
                ),
                if (_imageBytes != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(
                            _imageBytes!,
                            width: 90,
                            height: 90,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 10),
                        TextButton.icon(
                          onPressed: () => setState(() => _imageBytes = null),
                          icon: const Icon(Icons.close, color: Colors.red),
                          label: const Text(
                            'Remove',
                            style: TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
                _label('Date you need the cake'),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month_outlined),
                    label: Text(
                      _neededDate == null
                          ? 'Choose date'
                          : formatDateOnly(_neededDate!.toIso8601String()),
                    ),
                    style: _outlineStyle,
                  ),
                ),
                _label('How do you want to get the cake?'),
                _chips(
                  _receive,
                  _fulfillment,
                  (v) => setState(() => _fulfillment = v),
                ),
                const SizedBox(height: 10),
                if (_fulfillment == 'Pickup') ...[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.access_time),
                      label: Text(
                        _pickupTime == null
                            ? 'Preferred pickup time (optional)'
                            : 'Pickup at ${_pickupTime!.format(context)}',
                      ),
                      style: _outlineStyle,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'We will send you a notification when your cake is ready to pick up.',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ] else
                  TextFormField(
                    controller: _address,
                    maxLines: 2,
                    decoration: _decoration(
                      'Delivery address',
                      Icons.location_on_outlined,
                    ),
                  ),
                const SizedBox(height: 6),
                const Text(
                  'The price is confirmed by the bakery after they see your design.',
                  style: TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _saving ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.maroon,
                      disabledBackgroundColor: AppColors.maroon.withAlpha(150),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _saving ? 'Sending...' : 'Submit Request',
                      style: const TextStyle(fontSize: 18, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
