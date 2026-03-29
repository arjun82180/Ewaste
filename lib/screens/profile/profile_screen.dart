import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'edit_profile.dart';
import '../home/pickup_history_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? user;

  Future<Map<String, dynamic>?> _getUserData() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc =
    await FirebaseFirestore.instance.collection("users").doc(uid).get();
    return doc.data();
  }

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser;
  }

  /// 🔄 REFRESH USER AFTER EDIT PROFILE
  Future<void> _refreshUser() async {
    await user?.reload();
    setState(() {
      user = FirebaseAuth.instance.currentUser;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _getUserData(),
        builder: (context, snapshot) {
          final data = snapshot.data;

          return Column(
            children: [
              /// 🔝 HEADER WITH BACK BUTTON
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 36),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF2E7D32),
                      Color(0xFF66BB6A),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(30),
                  ),
                ),
                child: Stack(
                  children: [
                    /// ⬅️ BACK BUTTON
                    Positioned(
                      left: 8,
                      top: 0,
                      bottom: 0,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back,
                            color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),

                    /// PROFILE INFO
                    Center(
                      child: Column(
                        children: [
                          const CircleAvatar(
                            radius: 45,
                            backgroundColor: Colors.white,
                            child: Icon(Icons.person,
                                size: 50, color: Colors.green),
                          ),
                          const SizedBox(height: 12),

                          /// 👤 USER NAME
                          Text(
                            user?.displayName ?? "User Name",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 6),

                          /// 📍 CITY
                          Text(
                            data?["city"] ?? "City not set",
                            style:
                            const TextStyle(color: Colors.white70),
                          ),

                          const SizedBox(height: 6),
                          const Text(
                            "E-Waste Contributor ♻️",
                            style:
                            TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              /// OPTIONS
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _optionTile(
                      context,
                      icon: Icons.edit,
                      title: "Edit Profile",
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const EditProfile()),
                        );
                        _refreshUser();
                      },
                    ),

                    _optionTile(
                      context,
                      icon: Icons.history,
                      title: "My Pickup History",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                            const PickupHistoryScreen(),
                          ),
                        );
                      },
                    ),

                    _optionTile(
                      context,
                      icon: Icons.notifications,
                      title: "Notification Settings",
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                              Text("Feature coming soon")),
                        );
                      },
                    ),

                    _optionTile(
                      context,
                      icon: Icons.privacy_tip,
                      title: "Privacy Policy",
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            title:
                            const Text("Privacy Policy"),
                            content: const Text(
                                "Your data is securely stored and used only for pickup services."),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.pop(context),
                                child: const Text("OK"),
                              )
                            ],
                          ),
                        );
                      },
                    ),

                    _optionTile(
                      context,
                      icon: Icons.info_outline,
                      title: "About App",
                      onTap: () {
                        showAboutDialog(
                          context: context,
                          applicationName:
                          "E-Waste Manager",
                          applicationVersion: "1.0.0",
                          applicationLegalese:
                          "© 2025 E-Waste Management Project",
                        );
                      },
                    ),

                    const SizedBox(height: 10),

                    /// 🚪 LOGOUT
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(14),
                      ),
                      child: ListTile(
                        leading: const Icon(Icons.logout,
                            color: Colors.red),
                        title: const Text(
                          "Logout",
                          style:
                          TextStyle(color: Colors.red),
                        ),
                        onTap: () async {
                          await FirebaseAuth.instance.signOut();
                          Navigator.popUntil(
                              context, (route) => route.isFirst);
                        },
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

  /// 🔹 OPTION TILE
  Widget _optionTile(
      BuildContext context, {
        required IconData icon,
        required String title,
        required VoidCallback onTap,
      }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.green),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        trailing:
        const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
