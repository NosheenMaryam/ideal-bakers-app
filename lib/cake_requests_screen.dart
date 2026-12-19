import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'custom_cake_screen.dart';
import 'models/app_models.dart';
import 'repositories/db_repository.dart';
import 'theme.dart';
import 'utils.dart';
import 'widgets.dart';

class CakeRequestsScreen extends StatelessWidget {
  const CakeRequestsScreen({super.key});

  Future<void> _setStatus(
    BuildContext context,
    CakeRequest r,
    String status,
    String question,
    String yes,
  ) async {
    final bool ok = await confirmDialog(
      context,
      title: question,
      message: 'Cake: ${r.flavor}, ${r.size}',
      yesLabel: yes,
      noLabel: 'Back',
    );
    if (!ok || !context.mounted) return;
    try {
      await DbRepository.instance.updateCakeRequestStatus(r.id, status);
    } catch (e) {
      if (context.mounted) {
        showMsg(context, 'Could not update the request. Please try again.');
      }
    }
  }

  void _newRequest(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CustomCakeScreen(openRequestsAfter: false),
      ),
    );
  }

  String _statusText(CakeRequest r) {
    switch (r.status) {
      case 'Pending':
        return 'Pending: the bakery will send you a price';
      case 'Quoted':
        return 'Price: Rs. ${r.quotedPrice}. Please accept or decline';
      case 'Accepted':
        return 'Accepted: the bakery will start making your cake';
      case 'Preparing':
        return 'Your cake is being made';
      case 'Ready':
        return r.fulfillment == 'Pickup'
            ? 'Ready for pickup${r.readyNote.isNotEmpty ? ': ${r.readyNote}' : ''}'
            : 'Ready: our rider will bring it to you';
      case 'Out for Delivery':
        return 'The rider is on the way with your cake';
      default:
        return r.status;
    }
  }

  // Full details in a bottom sheet
  void _showDetails(BuildContext context, CakeRequest r) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              '${r.flavor} cake • ${r.size}',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            if (r.imageBase64.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.memory(
                  base64Decode(r.imageBase64),
                  height: 220,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 12),
            _line('Shape', r.shape),
            if (r.message.isNotEmpty) _line('Message', r.message),
            if (r.details.isNotEmpty) _line('Details', r.details),
            _line('Needed on', formatDateOnly(r.neededDate)),
            _line(
              'Receive by',
              r.fulfillment == 'Pickup'
                  ? 'Pickup from bakery${r.pickupTime.isNotEmpty ? ' at ${r.pickupTime}' : ''}'
                  : 'Delivery to ${r.address}',
            ),
            _line('Name', r.name),
            _line('Phone', r.phone),
            _line('Sent on', formatDate(r.createdAt)),
            _line('Status', r.status),
            if (r.quotedPrice > 0) _line('Price', 'Rs. ${r.quotedPrice}'),
            if (r.adminNote.isNotEmpty) _line('Bakery note', r.adminNote),
            if (r.readyNote.isNotEmpty) _line('Ready time', r.readyNote),
          ],
        ),
      ),
    );
  }

  Widget _line(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(label, style: const TextStyle(color: Colors.black54)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Cake Requests')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _newRequest(context),
        backgroundColor: AppColors.maroon,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New request'),
      ),
      body: StreamBuilder<List<CakeRequest>>(
        stream: DbRepository.instance.cakeRequestsStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return ErrorState(error: snapshot.error);
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final List<CakeRequest> requests = snapshot.data!;
          if (requests.isEmpty) {
            return const EmptyState(
              icon: Icons.cake_outlined,
              title: 'No cake requests yet',
              subtitle: 'Tap "New request" to design your own cake.',
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final CakeRequest r = requests[index];
              final Color color = statusColor(r.status);

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _showDetails(context, r),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _Thumb(base64: r.imageBase64),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${r.flavor} cake • ${r.size}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text('Shape: ${r.shape}'),
                                  if (r.message.isNotEmpty)
                                    Text('Message: "${r.message}"'),
                                  Text(
                                    'Needed on: ${formatDateOnly(r.neededDate)}',
                                  ),
                                  Text(
                                    r.fulfillment == 'Pickup'
                                        ? 'Pickup${r.pickupTime.isNotEmpty ? ' at ${r.pickupTime}' : ''}'
                                        : 'Delivery',
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: color.withAlpha(30),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      _statusText(r),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: color,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (r.adminNote.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Bakery: ${r.adminNote}',
                            style: const TextStyle(color: Colors.black87),
                          ),
                        ],
                        // The customer can answer a price, or cancel early
                        if (r.status == 'Quoted') ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => _setStatus(
                                    context,
                                    r,
                                    'Declined',
                                    'Decline this price?',
                                    'Decline',
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.red,
                                  ),
                                  child: const Text('Decline'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => _setStatus(
                                    context,
                                    r,
                                    'Accepted',
                                    'Accept Rs. ${r.quotedPrice}?',
                                    'Accept',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.maroon,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: const Text('Accept'),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (r.status == 'Pending') ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => _setStatus(
                                context,
                                r,
                                'Cancelled',
                                'Cancel request?',
                                'Yes, cancel',
                              ),
                              icon: const Icon(
                                Icons.cancel_outlined,
                                color: Colors.red,
                              ),
                              label: const Text(
                                'Cancel request',
                                style: TextStyle(color: Colors.red),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// Small picture of the cake. The picture is decoded only once.
class _Thumb extends StatefulWidget {
  final String base64;

  const _Thumb({required this.base64});

  @override
  State<_Thumb> createState() => _ThumbState();
}

class _ThumbState extends State<_Thumb> {
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    if (widget.base64.isNotEmpty) {
      try {
        _bytes = base64Decode(widget.base64);
      } catch (_) {
        _bytes = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final Uint8List? bytes = _bytes;
    if (bytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(bytes, width: 70, height: 70, fit: BoxFit.cover),
      );
    }
    return const CircleAvatar(
      radius: 35,
      backgroundColor: AppColors.yellow,
      child: Icon(Icons.cake, size: 32, color: AppColors.maroon),
    );
  }
}
