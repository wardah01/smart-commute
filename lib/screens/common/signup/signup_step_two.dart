import 'package:flutter/material.dart';
import 'package:smart_commute/screens/common/login_screen.dart';
import 'package:smart_commute/screens/driver/vehicle_detail_screen.dart';
import 'package:smart_commute/screens/passenger/passenger_home_screen.dart';
import 'package:smart_commute/services/auth_service.dart';


class SignupStepTwo extends StatefulWidget {
  final String name;
  final String email;
  final String phone;
  final String password;

  const SignupStepTwo({
    super.key,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });

  @override
  State<SignupStepTwo> createState() => _SignupStepTwoState();
}

class _SignupStepTwoState extends State<SignupStepTwo> {
  String? userType;
  String? gender;
   final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Complete Profile")),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Almost there!",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
        
              // ---------------- ROLE SELECTION ----------------
              Text(
                "Select User Type",
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              _roleSelection(),
        
              const SizedBox(height: 20),
        
              // ---------------- GENDER SELECTION ----------------
              Text("Gender", style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 3),
              _genderRadios(),
        
              const SizedBox(height: 10,),
        
              // ---------------- BUTTON ----------------
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: const Text("Create Account"),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(onPressed: (){
                 Navigator.pushReplacement(
                context,
                MaterialPageRoute(
          builder: (context) =>
              const LoginScreen(), 
                ),
              );
              },
               child: Text('Already have an account? Login'))
            ],
          ),
        ),
      ),
    );
  }

  // ================================================================
  // ROLE SELECTION — Toggle Buttons
  // ================================================================
  Widget _roleSelection() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 20),
              backgroundColor: userType == "Passenger"
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey.shade300,
            ),
            onPressed: () {
              setState(() {
                userType = "Passenger";
              });
            },
            child: const Text("Passenger"),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 20),
              backgroundColor: userType == "Driver"
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey.shade300,
            ),
            onPressed: () {
              setState(() {
                userType = "Driver";
              });
            },
            child: const Text("Driver"),
          ),
        ),
      ],
    );
  }

  // ================================================================
  // GENDER SELECTION
  // ================================================================

  Widget _genderRadios() {
    return Column(
      children: [
        _radioTile("Male"),
        _radioTile("Female"),
        _radioTile("Prefer not to say"),
      ],
    );
  }

  Widget _radioTile(String value) {
    return RadioListTile(
      title: Text(value),
      value: value,
      groupValue: gender,
      // ignore: deprecated_member_use
      onChanged: (v) => setState(() => gender = v),
      contentPadding: EdgeInsets.zero,
    );
  }

 

 // ================================================================
  // SUBMIT
  // ================================================================

 void _submit() async {
  // 1. Validation Check: Stop early if they didn't pick roles
  if (userType == null || gender == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Please complete all selections")),
    );
    return;
  }

  try {
    // 2. ONE Single Sign-Up Call
    final user = await _authService.signUp(
      email: widget.email.trim(),
      password: widget.password.trim(),
    );

    if (!mounted) return;

    if (user != null) {
      // 3. Prepare the Data Map
      Map<String, dynamic> userData = {
        "uid": user.uid,
        "name": widget.name,
        "email": widget.email,
        "phone": widget.phone,
        "userType": userType,
        "gender": gender,
      };

      // 4. Navigate based on Role
      if (userType == "Driver") {
        // Go to Vehicle Details (We save everything at the end for Drivers)
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => VehicleDetailScreen(userData: userData),
          ),
        );
      } else {
        // For Passengers, save to Firestore IMMEDIATELY
        await _authService.saveUserData(user, userData);
        
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const PassengerHomeScreen(),
          ),
        );
      }
      
      print("===== SIGNUP SUCCESS FOR ${userType?.toUpperCase()} =====");
    }
  } catch (e) {
    // 5. Catch ALL errors (e.g., "Email already in use")
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString())),
    );
  }
}
} 