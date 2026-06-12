import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_commute/screens/login_screen.dart';
import 'package:smart_commute/services/auth_service.dart';
import 'package:smart_commute/theme/app_colors.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Drawer(
      backgroundColor: AppColors.backgroundDark,
      child: SafeArea(
        child: Column(
          children: [
            _DrawerHeader(user: user),

            Padding(
              padding: const EdgeInsets.all(12.0),
              child: _DrawerActionTile(
                icon: Icons.help_outline,
                title: 'Help & Support',
                subtitle: 'Contact us or report a ride issue',
                onTap: () => _showSupportDialog(context),
              ),
            ),

            const Spacer(), // Pushes everything below to the floor

            Padding(
              padding: const EdgeInsets.all(12.0),
              child: _LogoutButton(onTap: () => _logout(context)),
            ),
          ],
        ),
      ),
    );
  }

  void _showSupportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          title: const Text(
            'Help & Support',
            style: TextStyle(
              color: AppColors.textDark,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: const Text(
            'For ride issues, missed rides, or booking disputes, contact support at support@smartcommute.app.',
            style: TextStyle(color: AppColors.textDarkMuted, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _logout(BuildContext context) async {
    await AuthService().signOut();

    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      LoginScreen.id,
      (route) => false,
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  final User? user;

  const _DrawerHeader({required this.user});

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return const _ProfileHeaderContent(
        fullName: 'Smart Commute',
        email: 'Not signed in',
        imageUrl: null,
      );
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user!.uid)
          .snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        final firstName = (data?['firstName'] ?? '').toString().trim();
        final lastName = (data?['lastName'] ?? '').toString().trim();
        final fullName = '$firstName $lastName'.trim();
        final email = (data?['email'] ?? user!.email ?? '').toString();
        final imageUrl = (data?['profileImageUrl'] ?? data?['profilePic'] ?? '')
            .toString();

        return _ProfileHeaderContent(
          fullName: fullName.isEmpty ? 'Smart Commute User' : fullName,
          email: email.isEmpty ? 'No email available' : email,
          imageUrl: imageUrl.isEmpty ? null : imageUrl,
        );
      },
    );
  }
}

class _ProfileHeaderContent extends StatelessWidget {
  final String fullName;
  final String email;
  final String? imageUrl;

  const _ProfileHeaderContent({
    required this.fullName,
    required this.email,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      decoration: const BoxDecoration(
        color: AppColors.surfaceDark,
        border: Border(bottom: BorderSide(color: AppColors.borderDark)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: AppColors.backgroundDark,
            backgroundImage: (imageUrl != null && imageUrl!.isNotEmpty)
                ? FileImage(File(imageUrl!)) as ImageProvider
                : null,
            child: (imageUrl == null || imageUrl!.isEmpty)
                ? const Icon(
                    Icons.person,
                    color: AppColors.textDarkMuted,
                    size: 36,
                  )
                : null,
          ),
          const SizedBox(height: 14),
          Text(
            fullName,
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            email,
            style: const TextStyle(
              color: AppColors.textDarkMuted,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _DrawerActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _DrawerActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      tileColor: AppColors.surfaceDark,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textDark,
          fontWeight: FontWeight.w700,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: AppColors.textDarkMuted, fontSize: 12),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final VoidCallback onTap;

  const _LogoutButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.logout),
        label: const Text('Logout'),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.redAccent,
          side: BorderSide(color: Colors.redAccent.withValues(alpha: 0.45)),
          backgroundColor: Colors.redAccent.withValues(alpha: 0.10),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
