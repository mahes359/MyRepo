import 'package:flutter/material.dart';
import '../../data/database/db_helper.dart';
import '../customer/customer_home.dart';

class CustomerOtpLogin extends StatefulWidget {
  const CustomerOtpLogin({super.key});

  @override
  State<CustomerOtpLogin> createState() => _CustomerOtpLoginState();
}

class _CustomerOtpLoginState extends State<CustomerOtpLogin> {
  final phoneCtrl = TextEditingController();
  final otpCtrl = TextEditingController();

  String? generatedOtp;
  bool otpSent = false;
  bool loading = false;

  void sendOtp() async {
    final phone = phoneCtrl.text.trim();

    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter phone number")),
      );
      return;
    }

    final customer = await DBHelper.getCustomerByPhone(phone);
    if (customer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No customer found with this number")),
      );
      return;
    }

    final otp =
        (100000 + (DateTime.now().millisecondsSinceEpoch % 900000)).toString();
    setState(() => generatedOtp = otp);

    await DBHelper.storeOtp(phone, otp);

    setState(() => otpSent = true);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("OTP Sent: $otp (Testing Mode)")),
    );
  }

  void verifyOtp() async {
    final phone = phoneCtrl.text.trim();
    final otp = otpCtrl.text.trim();

    final valid = await DBHelper.verifyOtp(phone, otp);
    if (!valid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid OTP")),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const CustomerHome()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Customer OTP Login")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: "Phone Number"),
            ),
            if (otpSent) ...[
              const SizedBox(height: 10),
              TextField(
                controller: otpCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Enter OTP"),
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: otpSent ? verifyOtp : sendOtp,
              child: Text(otpSent ? "Verify OTP" : "Send OTP"),
            ),
          ],
        ),
      ),
    );
  }
}
