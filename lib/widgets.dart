import 'package:flutter/material.dart';

import 'theme.dart';

// Big icon + text shown when a list is empty
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Colors.black26),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(fontSize: 18)),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Shown when Firestore gives an error (no internet, rules not published...)
class ErrorState extends StatelessWidget {
  final Object? error;

  const ErrorState({super.key, this.error});

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: Icons.cloud_off_outlined,
      title: 'Something went wrong',
      subtitle:
          'Please check your internet connection and try again.\n\n${error ?? ''}',
    );
  }
}

// Yes / No dialog. Returns true if the user pressed the yes button.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String yesLabel = 'Yes',
  String noLabel = 'No',
}) async {
  final bool? ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(noLabel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(
            yesLabel,
            style: const TextStyle(color: AppColors.maroon),
          ),
        ),
      ],
    ),
  );
  return ok == true;
}

// White rounded card with a heading (used on Checkout, Tracking...)
class SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const SectionCard({super.key, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}
