import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ChangeEmailScreen extends StatefulWidget {
  final int userId;

  const ChangeEmailScreen({
    super.key,
    required this.userId,
  });

  @override
  State<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends State<ChangeEmailScreen> {
  final emailController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future<void> changeEmail() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      _snack("Gmail хоосон байна");
      return;
    }

    if (!email.contains("@") || !email.contains(".")) {
      _snack("Зөв email оруулна уу");
      return;
    }

    setState(() => isLoading = true);

    final res = await ApiService.changeEmail(
      widget.userId,
      email,
    );

    if (!mounted) return;

    setState(() => isLoading = false);

    if (res?["success"] == true) {
      _snack(res?["message"] ?? "Gmail солигдлоо");
      Navigator.pop(context, true);
    } else {
      _snack(res?["error"] ?? "Алдаа гарлаа");
    }
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  InputDecoration _inputStyle(String hint, IconData icon) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.white70),
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white38),
      filled: true,
      fillColor: const Color(0xFF171720),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Colors.white10),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0xFFF2BE9A)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF03040A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF03040A),
        elevation: 0,
        title: const Text(
          "Gmail солих",
          style: TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            const SizedBox(height: 20),

            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              style: const TextStyle(color: Colors.white),
              decoration: _inputStyle("Шинэ Gmail", Icons.email),
            ),

            const SizedBox(height: 26),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: isLoading ? null : changeEmail,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF2BE9A),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.white24,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Gmail солих",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}