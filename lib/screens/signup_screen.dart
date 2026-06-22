import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_commute/screens/home_screen.dart';
import 'package:smart_commute/screens/login_screen.dart';
import 'package:smart_commute/services/auth_service.dart';
import 'package:smart_commute/theme/app_colors.dart';
import 'package:smart_commute/utils/app_loader.dart';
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
  bool _isLoading = false;
  File? _profileImageFile;
  bool _showGenderError = false;

  final List<String> professions = [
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
      if (_selectedGender == null || _selectedGender!.trim().isEmpty) {
        setState(() {
          _showGenderError = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please specify your gender'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      setState(() => _isLoading = true);
      try {
        final String finalProfession = _isOtherSelected
            ? _professionController.text.trim()
            : (_selectedProfession ?? '');

        final user = await AuthService().signUp(
          _firstnameController.text.trim(),
          _lastnameController.text.trim(),
          _emailController.text.trim(),
          _passwordController.text.trim(),
          _phoneController.text.trim(),
          finalProfession,
          _selectedGender,
          profileImageFile: _profileImageFile,
        );

        if (user != null && mounted) {
          Navigator.pushReplacementNamed(context, HomeScreen.id);
        } else if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Signup failed. Please try again.')),
          );
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _firstnameController.dispose();
    _lastnameController.dispose();
    _phoneController.dispose();
    _professionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();

    final XFile? pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      // On mobile/desktop: crop the selected file before using it.
      final File imageFile = File(pickedFile.path);
      final File? croppedResult = await _cropImage(imageFile);

      if (croppedResult != null && mounted) {
        setState(() {
          _profileImageFile = croppedResult;
        });
      }
    }
  }

  Future<File?> _cropImage(File imageFile) async {
    CroppedFile? croppedFile = await ImageCropper().cropImage(
      sourcePath: imageFile.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Profile Picture',
          toolbarColor: AppColors.surfaceDark,
          toolbarWidgetColor: AppColors.textDark,
          initAspectRatio: CropAspectRatioPreset.square,
          lockAspectRatio: true, // This ensures they can only crop a square
        ),
      ],
    );

    return croppedFile != null ? File(croppedFile.path) : null;
  }

  void _showFullImage() {
    if (_profileImageFile == null) return;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Hero(
            tag: 'profile_pic',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(_profileImageFile!, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ImageProvider<Object>? profileImageProvider =
        _profileImageFile != null ? FileImage(_profileImageFile!) : null;

    return Scaffold(
      appBar: AppBar(title: Text('Sign Up'), centerTitle: true),
      body: _isLoading
          ? const AppLoader(size: 32, strokeWidth: 3)
          : SafeArea(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        const SizedBox(height: 40),
                        Center(
                          child: Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              GestureDetector(
                                onTap: _showFullImage,
                                child: Hero(
                                  tag: 'profile_pic',
                                  child: CircleAvatar(
                                    radius: 55,
                                    backgroundColor: AppColors.surfaceDark,
                                    backgroundImage: profileImageProvider,
                                    child: profileImageProvider == null
                                        ? Icon(
                                            Icons.person,
                                            size: 60,
                                            color: AppColors.primary,
                                          )
                                        : null,
                                  ),
                                ),
                              ),

                              GestureDetector(
                                onTap: _pickImage,
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.textDark,
                                      width: 2,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.camera_alt,
                                    size: 20,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text("Add Profile Picture"),

                        const SizedBox(height: 48),

                        TextFormField(
                          controller: _firstnameController,
                          decoration: const InputDecoration(
                            hintText: "First Name",
                          ),
                          validator: Validators.validateName,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _lastnameController,
                          decoration: const InputDecoration(
                            hintText: "Last Name",
                          ),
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
                                _isObscure
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: AppColors.textDarkMuted,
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
                          keyboardType: TextInputType.phone,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          validator: Validators.validatePhone,
                          decoration: InputDecoration(hintText: 'Phone'),
                        ),

                        const SizedBox(height: 16),

                        DropdownButtonFormField<String>(
                          initialValue: _selectedProfession,
                          decoration: const InputDecoration(
                            hintText: 'Profession',
                          ),
                          items: professions.map((String val) {
                            return DropdownMenuItem(
                              value: val,
                              child: Text(val),
                            );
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
                            validator: (val) => (val == null || val.isEmpty)
                                ? 'Cannot be empty'
                                : null,
                          ),
                        ],

                        const SizedBox(height: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: double.infinity,
                              child: SegmentedButton<String>(
                                emptySelectionAllowed: true,
                                style: SegmentedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  selectedBackgroundColor: AppColors.primary,
                                  selectedForegroundColor: AppColors.textDark,
                                  foregroundColor: AppColors.textDarkHint,
                                  backgroundColor: AppColors.surfaceDark,

                    
                                  side: BorderSide(
                                    color: _showGenderError
                                        ? Colors.redAccent
                                        : AppColors.overlayDarkSoft,
                                    width: _showGenderError ? 1.5 : 1.0,
                                  ),
                                ),
                                segments: const [
                                  ButtonSegment(
                                    value: 'Male',
                                    label: Text('Male'),
                                  ),
                                  ButtonSegment(
                                    value: 'Female',
                                    label: Text('Female'),
                                  ),
                                  ButtonSegment(
                                    value: 'Other',
                                    label: Text('Other'),
                                  ),
                                ],
                                selected: _selectedGender == null
                                    ? <String>{}
                                    : {_selectedGender!},
                                onSelectionChanged: (newSelection) {
                                  setState(() {
                                    _selectedGender = newSelection.isEmpty
                                        ? null
                                        : newSelection.first;
                      
                                    if (_selectedGender != null) {
                                      _showGenderError = false;
                                    }
                                  });
                                },
                              ),
                            ),

                    
                            if (_showGenderError)
                              const Padding(
                                padding: EdgeInsets.only(left: 12.0, top: 6.0),
                                child: Text(
                                  'Gender selection is required',
                                  style: TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        CustomButton(
                          text: 'Create Account',
                          onPressed: () {
                            _handleSignup();
                          },
                        ),
                        const SizedBox(height: 24),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacementNamed(
                              context,
                              LoginScreen.id,
                            );
                          },
                          child: Text(
                            'Already have an account? Login',

                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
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
            ),
    );
  }
}
