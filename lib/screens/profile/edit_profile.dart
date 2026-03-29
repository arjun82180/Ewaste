import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({super.key});

  @override
  State<EditProfile> createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final nameController = TextEditingController();
  final cityController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  bool loading = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    nameController.text = user?.displayName ?? "";
    _loadUserData();
  }

  /// 🔄 LOAD USER DATA FROM FIRESTORE
  Future<void> _loadUserData() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc =
    await FirebaseFirestore.instance.collection("users").doc(uid).get();

    if (doc.exists && doc.data() != null) {
      final data = doc.data()!;
      cityController.text = data["city"] ?? "";
      phoneController.text = data["phone"] ?? "";
      addressController.text = data["address"] ?? "";
    }
  }

  /// 🚀 FAST + OPTIMIZED UPDATE
  Future<void> updateProfile() async {
    if (nameController.text.trim().isEmpty ||
        cityController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Name & City are required")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final user = FirebaseAuth.instance.currentUser!;
      final uid = user.uid;

      await Future.wait([
        /// 🔐 UPDATE AUTH NAME
        user.updateDisplayName(nameController.text.trim()),

        /// 🗄️ UPDATE FIRESTORE
        FirebaseFirestore.instance.collection("users").doc(uid).set({
          "name": nameController.text.trim(),
          "city": cityController.text.trim(),
          "phone": phoneController.text.trim(),
          "address": addressController.text.trim(),
          "email": user.email,
          "updatedAt": Timestamp.now(),
        }, SetOptions(merge: true)),
      ]);

      await user.reload();

      setState(() => loading = false);

      /// ✅ SUCCESS DIALOG
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: const [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 8),
              Text("Profile Updated"),
            ],
          ),
          content: const Text(
            "Your profile details have been updated successfully.",
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text("OK"),
            ),
          ],
        ),
      );
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Profile"),
        centerTitle: true,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFE8F5E9), Colors.white],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            elevation: 6,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  /// 👤 AVATAR
                  const CircleAvatar(
                    radius: 42,
                    backgroundColor: Color(0xFFE8F5E9),
                    child:
                    Icon(Icons.person, size: 48, color: Colors.green),
                  ),

                  const SizedBox(height: 14),

                  const Text(
                    "Update Your Profile",
                    style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 25),

                  /// NAME
                  _field(
                    controller: nameController,
                    label: "Full Name",
                    icon: Icons.person,
                  ),

                  const SizedBox(height: 16),

                  /// CITY
                  _field(
                    controller: cityController,
                    label: "City",
                    icon: Icons.location_city,
                  ),

                  const SizedBox(height: 16),

                  /// PHONE
                  _field(
                    controller: phoneController,
                    label: "Phone Number",
                    icon: Icons.phone,
                    keyboard: TextInputType.phone,
                  ),

                  const SizedBox(height: 16),

                  /// ADDRESS
                  _field(
                    controller: addressController,
                    label: "Address",
                    icon: Icons.home,
                    maxLines: 2,
                  ),

                  const SizedBox(height: 30),

                  /// SAVE BUTTON
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: loading ? null : updateProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding:
                        const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: loading
                          ? const CircularProgressIndicator(
                        color: Colors.white,
                      )
                          : const Text(
                        "Save Changes",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 🔹 REUSABLE FIELD (UI SAME)
  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboard = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
