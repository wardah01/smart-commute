import 'package:flutter/material.dart';
import 'package:smart_commute/screens/login_screen.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/validators.dart';
import 'package:smart_commute/widgets/custom_button.dart';

class SignupScreen extends StatefulWidget {
  static const String id = 'signup_screen';
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firstnameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _isObscure = true;
  void _handleSignup() {
    if (_formKey.currentState!.validate()) {
      final firstname = _firstnameController.text.trim();
      final lastname = _lastnameController.text.trim();
      final phone = _phoneController.text.trim();
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();

      print("Creating account for $firstname $lastname with phone $phone");

      // This is where you will eventually call:
      // AuthService().register(email, password, name, phone);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 100),
                Text(
                  "Signup",
                  style: TextStyle(
                    fontSize: 35,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 48),

                TextFormField(
                  controller: _firstnameController,
                  decoration: const InputDecoration(hintText: "First Name"),
                  validator: Validators.validateName,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _lastnameController,
                  decoration: const InputDecoration(hintText: "Last Name"),
                  validator: Validators.validateName,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(hintText: "Email"),
                  validator: Validators.validateEmail,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  validator: Validators.validatePassword,
                  obscureText: _isObscure,
                  decoration: InputDecoration(
                    hintText: "Password",

                    suffixIcon: IconButton(
                      icon: Icon(
                        _isObscure ? Icons.visibility_off : Icons.visibility,
                        color: Colors.white60,
                      ),
                      onPressed: () {
                        setState(() {
                          _isObscure = !_isObscure;
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phoneController,
                  decoration: InputDecoration(hintText: 'Phone'),
                ),
                const SizedBox(height: 32),
                CustomButton(
                  text: 'Signup',
                  onPressed: () {
                    _handleSignup();
                  },
                ),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: () {
                    Navigator.pushReplacementNamed(context, LoginScreen.id);
                  },
                  child: Text(
                    'Already have an account? Login',

                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textDarkMuted,
                      fontWeight: FontWeight.bold,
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
