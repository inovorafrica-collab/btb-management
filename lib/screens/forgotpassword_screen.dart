import 'package:flutter/material.dart';

const Color primaryRed = Color(0xFFD32F2F);

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _resetPassword() {
    if (_formKey.currentState!.validate()) {
      // Show a confirmation message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Password reset link sent to your email."),
        ),
      );
      // Optionally navigate back to login after a delay
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.pop(context); // or pushReplacementNamed
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 800;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: isDesktop
            ? Row(
                children: [
                  /// 🔴 LEFT RED PANEL (Desktop/Web)
                  Expanded(
                    flex: 5,
                    child: Container(
                      color: primaryRed,
                      child: const Center(
                        child: Text(
                          "BTB Insurance Broker Ltd",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),

                  /// ⚪ RIGHT FORM
                  Expanded(
                    flex: 5,
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(40),
                        child: SizedBox(
                          width: 400,
                          child: _buildForm(),
                        ),
                      ),
                    ),
                  ),
                ],
              )

            /// 📱 MOBILE LAYOUT
            : SingleChildScrollView(
                child: Column(
                  children: [
                    /// 🔴 Curved Header
                    Container(
                      height: 260,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: primaryRed,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(60),
                          bottomRight: Radius.circular(60),
                        ),
                      ),
                      child: const Center(
                        child: Text(
                          "BTB Insurance Broker Ltd",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: _buildForm(),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  /// 📧 FORGOT PASSWORD FORM
  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          /// Instructions
          const Text(
            "Enter your email address and we'll send you a link to reset your password.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 30),

          /// Email Field
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              hintText: "Email",
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return "Please enter your email";
              }
              if (!value.contains('@') || !value.contains('.')) {
                return "Enter a valid email";
              }
              return null;
            },
          ),

          const SizedBox(height: 30),

          /// Reset Password Button
          ElevatedButton(
            onPressed: _resetPassword,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryRed,
              minimumSize: const Size(double.infinity, 55),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: const Text(
              "Reset Password",
              style: TextStyle(fontSize: 16),
            ),
          ),

          const SizedBox(height: 25),

          /// Back to Login
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Remember your password? "),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context); // go back to login screen
                },
                child: const Text(
                  "Log In",
                  style: TextStyle(
                    color: primaryRed,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }
}