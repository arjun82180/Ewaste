import 'package:ewaste/admin/admin_dashboard.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../home/final_deshboard.dart';
import 'signup_screen.dart';
import 'forgot_password.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();

  bool loading = false;
  bool hidePassword = true;

  // ================= EMAIL LOGIN =================
  Future<void> loginWithEmail() async {
    if (email.text.trim().isEmpty || password.text.trim().isEmpty) {
      _snack("Please fill all fields");
      return;
    }

    setState(() => loading = true);

    try {
      final result = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text.trim(),
      );

      await _redirectUser(result.user!.uid);
    } catch (e) {
      _snack(e.toString());
    }

    setState(() => loading = false);
  }

  // ================= GOOGLE LOGIN =================
  Future<void> loginWithGoogle() async {
    try {
      setState(() => loading = true);

      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        setState(() => loading = false);
        return;
      }

      final googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final result =
      await FirebaseAuth.instance.signInWithCredential(credential);

      await _createUserIfNotExists(result.user!);
      await _redirectUser(result.user!.uid);
    } catch (e) {
      _snack(e.toString());
    }

    setState(() => loading = false);
  }

  // ================= CREATE USER =================
  Future<void> _createUserIfNotExists(User user) async {
    final ref =
    FirebaseFirestore.instance.collection("users").doc(user.uid);

    if (!(await ref.get()).exists) {
      await ref.set({
        "name": user.displayName ?? "",
        "email": user.email,
        "role": "user",
        "createdAt": FieldValue.serverTimestamp(),
      });
    }
  }

  // ================= ROLE REDIRECT =================
  Future<void> _redirectUser(String uid) async {
    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();

    _successDialog();
    await Future.delayed(const Duration(seconds: 1));
    Navigator.pop(context);

    if (doc.exists && doc.data()?["role"] == "admin") {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const AdminDashboard()));
    } else {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const FinalDashboard()));
    }
  }

  // ================= UI HELPERS =================
  void _snack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  void _successDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.check_circle, size: 60, color: Colors.green),
              SizedBox(height: 12),
              Text("Login Successful",
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 6),
              Text("Redirecting...", style: TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1B5E20), Color(0xFF66BB6A)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.green.shade50,
                    child: const Icon(Icons.recycling,
                        size: 44, color: Colors.green),
                  ),
                  const SizedBox(height: 18),

                  const Text("E-Waste Manager",
                      style:
                      TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  const Text("Welcome back 👋",
                      style: TextStyle(color: Colors.grey)),

                  const SizedBox(height: 30),

                  _field("Email", Icons.email, email),
                  const SizedBox(height: 16),

                  _field("Password", Icons.lock, password,
                      isPassword: true),

                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => ForgotPassword())),
                      child: const Text("Forgot password?"),
                    ),
                  ),

                  const SizedBox(height: 6),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: loading ? null : loginWithEmail,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: loading
                          ? const CircularProgressIndicator(
                          color: Colors.white)
                          : const Text("Login",
                          style: TextStyle(fontSize: 16)),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(children: const [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text("OR"),
                    ),
                    Expanded(child: Divider()),
                  ]),

                  const SizedBox(height: 18),

                  OutlinedButton(
                    onPressed: loginWithGoogle,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.g_mobiledata,
                            size: 34, color: Colors.red),
                        SizedBox(width: 8),
                        Text("Continue with Google",
                            style: TextStyle(fontSize: 15)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Don’t have an account?"),
                      TextButton(
                        onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const SignupScreen())),
                        child: const Text("Sign Up",
                            style:
                            TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(String label, IconData icon, TextEditingController c,
      {bool isPassword = false}) {
    return TextField(
      controller: c,
      obscureText: isPassword ? hidePassword : false,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: isPassword
            ? IconButton(
          icon: Icon(
              hidePassword ? Icons.visibility : Icons.visibility_off),
          onPressed: () =>
              setState(() => hidePassword = !hidePassword),
        )
            : null,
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
