import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ContactFooter extends StatelessWidget {
  const ContactFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(),
          const SizedBox(height: 12),
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('app_config')
                .doc('contact_info')
                .snapshots(),
            builder: (context, snapshot) {
              final data = snapshot.data?.data() ?? {};

              final phone = data['phone'] as String? ?? '+977-9800000000';
              final email = data['email'] as String? ?? 'support@fiteatsnepal.com';
              final location =
                  data['location'] as String? ?? 'Kathmandu, Nepal';

              return Wrap(
                alignment: WrapAlignment.center,
                spacing: 24,
                runSpacing: 8,
                children: [
                  _ContactChip(
                    icon: Icons.phone,
                    label: phone,
                  ),
                  _ContactChip(
                    icon: Icons.location_on_outlined,
                    label: location,
                  ),
                  _ContactChip(
                    icon: Icons.email_outlined,
                    label: email,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ContactChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ContactChip({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}

