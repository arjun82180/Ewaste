import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../auth/login_screen.dart';
import 'change_password_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showLanguageDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          const Text(
            "Select Language",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Divider(),

          ListTile(
            leading: const Icon(Icons.language, color: Colors.green),
            title: const Text("English"),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Language set to English")),
              );
            },
          ),

          ListTile(
            leading: const Icon(Icons.language, color: Colors.green),
            title: const Text("Hindi (हिंदी)"),
            onTap: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Language set to Hindi")),
              );
            },
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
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

                /// TITLE
                const Center(
                  child: Column(
                    children: [
                      Icon(Icons.settings,
                          size: 50, color: Colors.white),
                      SizedBox(height: 10),
                      Text(
                        "Settings",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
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
                _settingTile(
                  icon: Icons.lock,
                  title: "Change Password",
                  subtitle: "Update your account password",
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                        const ChangePasswordScreen(),
                      ),
                    );
                  },
                ),

                _settingTile(
                  icon: Icons.notifications,
                  title: "Notification Preferences",
                  subtitle: "Manage alerts & updates",
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("Coming soon 🔔")),
                    );
                  },
                ),

                _settingTile(
                  icon: Icons.language,
                  title: "Language",
                  subtitle: "English / Hindi",
                  onTap: () => _showLanguageDialog(context),
                ),

                _settingTile(
                  icon: Icons.privacy_tip,
                  title: "Privacy Policy",
                  subtitle: "How we handle your data",
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text("Privacy Policy"),
                        content: const Text(
                          "Your data is securely stored and used only for e-waste pickup services.",
                        ),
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

                _settingTile(
                  icon: Icons.description,
                  title: "Terms & Conditions",
                  subtitle: "App usage rules",
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title:
                        const Text("Terms & Conditions"),
                        content: const Text(
                          "This application is developed for educational and environmental awareness purposes.",
                        ),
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

                _settingTile(
                  icon: Icons.info_outline,
                  title: "About App",
                  subtitle: "Version & developer info",
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: "E-Waste Manager",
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
                    borderRadius: BorderRadius.circular(14),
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
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                          const LoginScreen(),
                        ),
                            (route) => false,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 REUSABLE TILE
  Widget _settingTile({
    required IconData icon,
    required String title,
    required String subtitle,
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
        subtitle: Text(subtitle),
        trailing:
        const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}
