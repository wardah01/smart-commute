import 'package:flutter/material.dart';
import 'package:smart_commute/screens/home_screen.dart';
import 'package:smart_commute/screens/login_screen.dart';
import 'package:smart_commute/services/auth_service.dart';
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
  final _professionController = TextEditingController();


  bool _isObscure = true;
  bool _isOtherSelected = false;
  String? _selectedProfession;
  String? _selectedGender; 



  final List<String> Professions = [
    'Business / Entrepreneur',
    'Corporate / Office Staff',
    'Creative / Freelancer',
    'Doctor / Healthcare',
    'Driver / Logistics',
    'Engineer / Architect',
    'Law / Legal',
    'Other',
    'Software / IT',
    'Student',
    'Teacher / Educator',
    'Technician / Skilled Trade',
  ];


  void _handleSignup() async {
    if (_formKey.currentState!.validate()) {
      try {
        // If 'Other' is selected, take text from controller.
        // Otherwise, take the dropdown value.
        final String finalProfession = _isOtherSelected
            ? _professionController.text.trim()
            : (_selectedProfession ?? '');

        final user = await AuthService().signUp(
          _firstnameController.text.trim(),
          _lastnameController.text.trim(),
          _emailController.text.trim(),
          _passwordController.text.trim(),
          _phoneController.text.trim(),
          finalProfession, // Pass the final string here
        );

        if (user != null && mounted) {
          Navigator.pushReplacementNamed(context, HomeScreen.id);
        }
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
      }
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
                  validator: Validators.validatePhone,
                  decoration: InputDecoration(hintText: 'Phone'),
                ),

                const SizedBox(height: 16),


                DropdownButtonFormField<String>(
                  value: _selectedProfession,
                  decoration: const InputDecoration(hintText: 'Profession'),
                  items: Professions.map((String val) {
                    return DropdownMenuItem(value: val, child: Text(val));
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedProfession = val;
                      _isOtherSelected = (val == 'Other');
                    });
                  },
                  validator: (val) =>
                      val == null ? 'Please select a profession' : null,
                ),

                
                if (_isOtherSelected) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _professionController,
                    decoration: const InputDecoration(
                      hintText: 'Specify your profession',
                    ),
                    validator: (val) =>
                        (val == null || val.isEmpty) ? 'Cannot be empty' : null,
                  ),
                ],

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
