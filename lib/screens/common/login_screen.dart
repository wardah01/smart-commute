import 'package:flutter/material.dart';
import 'package:smart_commute/screens/common/signup/signup_step_one.dart';
import 'package:smart_commute/screens/driver/driver_home_screen.dart';
import 'package:smart_commute/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
   final emailController = TextEditingController();
    final passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar( title: const Text("Login")),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
              
                
           TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: "Email",
                  hintText: 'enter a valid email'),
                  validator: (v) {
                    if (v == null || v.isEmpty) return "Enter email";
                    if (!v.contains("@")) return "Invalid email";
                    return null;
                  },
                ),
          
                const SizedBox(height: 16),
          TextFormField(
                  controller: passwordController,
                  decoration: const InputDecoration(labelText: "Password"),
                  obscureText: true,
                  validator: (v) {
                    if (v == null || v.length < 6) {
                      return "Incorrect Password";
                    }
                    return null;
                  },
                ),
          
                const SizedBox(height: 32),
               SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Text("Login"),
                ),
              ),
             const SizedBox(height: 16),
              TextButton(onPressed: (){
                 Navigator.pushReplacement(
                context,
                MaterialPageRoute(
          builder: (context) =>
              const SignupStepOne(), // Ensure you have a HomeScreen class created
                ),
              );
              },
               child: Text('Dont have an account? Signup'))
          ],
                )),
        ),
      ),
    );
  }




 Future<void> _submit() async {
  
  if (!_formKey.currentState!.validate()) {
    return; 
  }

  final email = emailController.text.trim();
  final password = passwordController.text.trim();

  try {
    final authService = AuthService();

    final user = await authService.login(
      email: email,
      password: password,
    );

    if (!mounted) return;

    if (user != null) {
      Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const DriverHomeScreen(), // Ensure you have a HomeScreen class created
      ),
    );
    }
  } catch (e) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString())),
    );
  }
}

}

