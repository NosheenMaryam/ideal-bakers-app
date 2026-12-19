import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'cake_requests_screen.dart';
import 'config.dart';
import 'models/app_models.dart';
import 'orders_screen.dart';
import 'services/auth_helpers.dart';
import 'repositories/db_repository.dart';
import 'services/push_service.dart';
import 'theme.dart';
import 'utils.dart';
import 'widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _info(BuildContext context, String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  // Admin only: copy the menu of lib/data/menu_data.dart into Firestore
  Future<void> _uploadMenu(BuildContext context) async {
    final bool ok = await confirmDialog(
      context,
      title: 'Upload menu?',
      message: 'This copies the local menu (categories and items) to the Firestore database.',
      yesLabel: 'Upload',
      noLabel: 'Cancel',
    );
    if (!ok || !context.mounted) return;
    try {
      final int count = await DbRepository.instance.uploadLocalMenu();
      if (context.mounted) showMsg(context, 'Menu uploaded ($count items).');
    } catch (e) {
      if (context.mounted) showMsg(context, 'Could not upload the menu: $e');
    }
  }

  // Firebase emails the user a link to choose a new password
  Future<void> _changePassword(BuildContext context, String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (context.mounted) {
        showMsg(context, 'Password reset link sent to $email');
      }
    } on FirebaseAuthException catch (e) {
      if (context.mounted) showMsg(context, authMessage(e));
    } catch (e) {
      if (context.mounted) showMsg(context, 'Could not send the email: $e');
    }
  }

  Widget _tile(
    IconData icon,
    String title, {
    String? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.maroon),
      title: Text(title),
      trailing: trailing != null
          ? Text(trailing, style: const TextStyle(color: Colors.black54))
          : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _stat(String value, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  // Small grey heading above a group
  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 22, 4, 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          letterSpacing: 1,
          fontWeight: FontWeight.w700,
          color: Colors.black54,
        ),
      ),
    );
  }

  // White rounded group with thin dividers between the rows
  Widget _card(List<Widget> rows) {
    final List<Widget> children = [];
    for (int i = 0; i < rows.length; i++) {
      if (i > 0) children.add(const Divider(height: 1, indent: 56));
      children.add(rows[i]);
    }
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(children: children),
    );
  }

  @override
  Widget build(BuildContext context) {
    final User? user = FirebaseAuth.instance.currentUser;
    final String email = user?.email ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: StreamBuilder<Map<String, dynamic>>(
        stream: DbRepository.instance.profileStream(),
        builder: (context, snapshot) {
          final Map<String, dynamic> p = snapshot.data ?? {};

          // Name: Firestore first, then Firebase Auth, then a default
          String name = (p['name'] ?? '').toString();
          if (name.isEmpty) name = user?.displayName ?? '';
          if (name.isEmpty) name = 'Ideal Bakers Customer';

          final String phone = (p['phone'] ?? '').toString();
          final String address = (p['address'] ?? '').toString();

          final DateTime? created = user?.metadata.creationTime;
          final String memberSince = created == null
              ? '-'
              : formatDateOnly(created.toIso8601String());

          void edit() => showDialog<void>(
            context: context,
            builder: (context) =>
                _EditProfileDialog(name: name, phone: phone, address: address),
          );

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
            children: [
              // ---- Header: avatar, name, email ----
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.maroon,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 34,
                          backgroundColor: AppColors.yellow,
                          child: Text(
                            name[0].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 30,
                              color: AppColors.maroon,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit profile',
                          onPressed: edit,
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(30),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: StreamBuilder<List<OrderModel>>(
                        stream: DbRepository.instance.ordersStream(),
                        builder: (context, orderSnap) {
                          final int count = orderSnap.data?.length ?? 0;
                          return Row(
                            children: [
                              _stat('$count', 'Total orders'),
                              _stat(memberSince, 'Member since'),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // ---- Contact details ----
              _section('Contact details'),
              _card([
                _tile(
                  Icons.phone_outlined,
                  phone.isEmpty ? 'Add phone number' : phone,
                  onTap: edit,
                ),
                _tile(
                  Icons.location_on_outlined,
                  address.isEmpty ? 'Add delivery address' : address,
                  onTap: edit,
                ),
              ]),

              // ---- Orders ----
              _section('My orders'),
              _card([
                _tile(
                  Icons.receipt_long,
                  'Order History',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const OrdersScreen()),
                  ),
                ),
                _tile(
                  Icons.cake_outlined,
                  'My Cake Requests',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CakeRequestsScreen(),
                    ),
                  ),
                ),
                _tile(
                  Icons.payments_outlined,
                  'Payment Methods',
                  onTap: () => _info(
                    context,
                    'Payment Methods',
                    'Cash on Delivery for delivery orders, and pay at the bakery '
                        'for pickup orders.\n\n'
                        'Delivery charge: Rs. ${AppConfig.deliveryCharge}.',
                  ),
                ),
              ]),

              // ---- Account and help ----
              _section('Account and help'),
              _card([
                _tile(
                  Icons.lock_reset,
                  'Change Password',
                  onTap: email.isEmpty
                      ? null
                      : () => _changePassword(context, email),
                ),
                _tile(
                  Icons.notifications_active_outlined,
                  'Notification check',
                  onTap: () async {
                    showMsg(context, 'Checking notifications...');
                    final String report = await PushService.instance.diagnose();
                    if (context.mounted) {
                      _info(context, 'Notification check', report);
                    }
                  },
                ),
                _tile(
                  Icons.help_outline,
                  'Help & Support',
                  onTap: () => _info(
                    context,
                    'Help & Support',
                    'Call the bakery: ${AppConfig.bakeryPhone}\n'
                        'or visit your nearest Ideal Bakers branch.',
                  ),
                ),
                _tile(
                  Icons.info_outline,
                  'About Us',
                  onTap: () => _info(
                    context,
                    'About Us',
                    'The Ideal Bakers app: browse the menu, order, '
                        'customize your cake and track your order.',
                  ),
                ),
              ]),
              // Only bakery staff (documents in "admins") see this
              FutureBuilder<bool>(
                future: DbRepository.instance.isAdmin(),
                builder: (context, snap) {
                  if (snap.data != true) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _card([
                      _tile(
                        Icons.cloud_upload_outlined,
                        'Admin: upload menu to database',
                        onTap: () => _uploadMenu(context),
                      ),
                    ]),
                  );
                },
              ),
              const SizedBox(height: 20),

              OutlinedButton.icon(
                onPressed: () => confirmAndLogout(context),
                icon: const Icon(Icons.logout),
                label: const Text('Log out'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: BorderSide(color: Colors.red.shade200),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 12),
              const Center(
                child: Text(
                  '${AppConfig.bakeryName}  •  Especially for you',
                  style: TextStyle(fontSize: 12, color: Colors.black45),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Popup to edit name, phone and address
class _EditProfileDialog extends StatefulWidget {
  final String name;
  final String phone;
  final String address;

  const _EditProfileDialog({
    required this.name,
    required this.phone,
    required this.address,
  });

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.name,
  );
  late final TextEditingController _phone = TextEditingController(
    text: widget.phone,
  );
  late final TextEditingController _address = TextEditingController(
    text: widget.address,
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String name = _name.text.trim();
    final String phone = _phone.text.trim();

    if (name.length < 3) {
      setState(() => _error = 'Please enter your full name');
      return;
    }
    if (phone.isNotEmpty && !RegExp(r'^[0-9+\-\s]{10,15}$').hasMatch(phone)) {
      setState(() => _error = 'Please enter a valid phone number');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await DbRepository.instance.updateProfile(
        name: name,
        phone: phone,
        address: _address.text.trim(),
      );
      // Keep the Firebase Auth name in sync too (used by the drawer)
      final User? user = FirebaseAuth.instance.currentUser;
      await user?.updateDisplayName(name);
      await user?.reload();

      if (!mounted) return;
      Navigator.pop(context);
      showMsg(context, 'Profile updated');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Could not save: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit profile'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Full name'),
            ),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone number'),
            ),
            TextField(
              controller: _address,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Delivery address'),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _saving ? null : _save,
          child: Text(
            _saving ? 'Saving...' : 'Save',
            style: const TextStyle(color: AppColors.maroon),
          ),
        ),
      ],
    );
  }
}
