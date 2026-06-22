import 'dart:io'; // ✅ Added to read local file images
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_commute/screens/main_app_shell.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/app_loader.dart';
import 'package:smart_commute/utils/dynamicgreeting.dart';
import 'package:smart_commute/utils/string_extentions.dart';

class HomeScreen extends StatelessWidget {
  static const String id = 'home_screen';
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          Navigator.pushReplacementNamed(context, 'auth_wrapper');
        }
      });

      return const Scaffold(
        backgroundColor: AppColors.backgroundDark,
        body: AppLoader(size: 32, strokeWidth: 3, color: AppColors.textDarkMuted),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Smart Commute",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: AppColors.textDark,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            // Dynamic Greeting Header
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(currentUser.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                // Return an empty space fallback if the stream hasn't emitted data yet
                if (!snapshot.hasData) {
                  return const SizedBox(height: 44);
                }

                final userData = snapshot.data?.data();
                final name = userData?['firstName'] ?? 'User';
                // ✅ Updated to look for your correct local path field key
                final imageUrl = userData?['profileImageUrl']?.toString() ?? '';

                return Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.surfaceDark,
                      // ✅ Updated to load directly from your phone's storage
                      backgroundImage: imageUrl.isNotEmpty
                          ? FileImage(File(imageUrl)) as ImageProvider
                          : null,
                      child: imageUrl.isEmpty
                          ? const Icon(
                              Icons.person,
                              color: AppColors.textDarkMuted,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          getGreeting(),
                          style: const TextStyle(
                            color: AppColors.textDarkSoft,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                        name.toString().toTitleCase(),
                          style: const TextStyle(
                            color: AppColors.textDark,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 30),

            // Direct Navigation Cards (Unchanged functionality)
            Expanded(
              child: HomeChoiceCard(
                title: "Find a Ride",
                subtitle: "Book a seat and travel comfortably to your destination",
                icon: Icons.hail,
                iconColor: AppColors.primary,
                onTap: () {
                  Navigator.pushNamed(context, MainAppShell.id, arguments: 0);
                },
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: HomeChoiceCard(
                title: "Offer a Ride",
                subtitle: "Share your empty seats and earn while you commute",
                icon: Icons.directions_car,
                iconColor: AppColors.primary,
                onTap: () {
                  Navigator.pushNamed(context, MainAppShell.id, arguments: 1);
                },
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class HomeChoiceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const HomeChoiceCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.surfaceDark,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: AppColors.borderDark),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 44, color: iconColor),
                ),
                const SizedBox(height: 20),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textDarkSoft,
                      fontSize: 13,
                      height: 1.4,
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