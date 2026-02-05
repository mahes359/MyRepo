import 'package:flutter/material.dart';
import '../../data/database/db_helper.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final usernameCtrl = TextEditingController();
  final newPasswordCtrl = TextEditingController();
  final otpCtrl = TextEditingController();

  bool otpSent = false;
  String? generatedOtp;
  Map<String, dynamic>? userData;

  void sendOtp() async {
    final username = usernameCtrl.text.trim();
    if (username.isEmpty) {
      msg("Enter your username");
      return;
    }

    // Check if user exists
    final db = await DBHelper.db;
    final res = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );

    if (res.isEmpty) {
      msg("No user found!");
      return;
    }

    userData = res.first;

    // Generate OTP
    generatedOtp = (1000 + (DateTime.now().millisecond % 9000)).toString();

    setState(() {
      otpSent = true;
    });

    msg("Your OTP is: $generatedOtp");
  }

  void resetPassword() async {
    if (otpCtrl.text.trim() != generatedOtp) {
      msg("Invalid OTP");
      return;
    }

    if (newPasswordCtrl.text.trim().isEmpty) {
      msg("Enter a new password");
      return;
    }

    final db = await DBHelper.db;
    await db.update(
      'users',
      {
        'password': newPasswordCtrl.text.trim(),
      },
      where: "id = ?",
      whereArgs: [userData!['id']],
    );

    msg("Password updated successfully!");

    Navigator.pop(context); // return to login page
  }

  void msg(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Forgot Password")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: usernameCtrl,
              decoration: const InputDecoration(labelText: "Username"),
            ),
            const SizedBox(height: 20),

            // SEND OTP BUTTON
            if (!otpSent)
              ElevatedButton(
                onPressed: sendOtp,
                child: const Text("Send OTP"),
              ),

            // OTP + NEW PASSWORD FORM
            if (otpSent) ...[
              TextField(
                controller: otpCtrl,
                decoration: const InputDecoration(labelText: "Enter OTP"),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: newPasswordCtrl,
                obscureText: true,
                decoration: const InputDecoration(labelText: "New Password"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: resetPassword,
                child: const Text("Reset Password"),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
