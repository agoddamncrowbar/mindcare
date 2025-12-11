import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'doctor_panel.dart';

class DoctorSignupScreen extends StatefulWidget {
  const DoctorSignupScreen({super.key});

  @override
  State<DoctorSignupScreen> createState() => _DoctorSignupScreenState();
}

class _DoctorSignupScreenState extends State<DoctorSignupScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final contact = TextEditingController();
  final organization = TextEditingController();
  final qualification = TextEditingController();
  final experience = TextEditingController();
  final bio = TextEditingController();
  bool _obscurePassword = true;

  Future<void> signupDoctor() async {
    try {
      UserCredential cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.text.trim(),
        password: password.text.trim(),
      );

      String uid = cred.user!.uid;

      await FirebaseDatabase.instance.ref("doctors/$uid").set({
        "doctorId": uid,
        "fullName": name.text.trim(),
        "email": email.text.trim(),
        "contact": contact.text.trim(),
        "organization": organization.text.trim(),
        "qualification": qualification.text.trim(),
        "yearsExperience": experience.text.trim(),
        "bio": bio.text.trim(),
        "createdAt": DateTime.now().millisecondsSinceEpoch,
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DoctorPanel()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Signup failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Theme Colors
    const primaryColor = Color(0xFF6B9080);
    const secondaryColor = Color(0xFFA4C3B2);
    const bgColor = Color(0xFFF6FFF8);
    const surfaceColor = Color(0xFFFFFFFF);
    const textPrimary = Color(0xFF2F3E46);
    const textSecondary = Color(0xFF757575);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: surfaceColor,
        elevation: 2,
        title: const Text(
          "Doctor Signup",
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: primaryColor,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Full Name
            _buildTextField(name, "Full Name", textPrimary, textSecondary, surfaceColor, secondaryColor),
            const SizedBox(height: 12),
            // Email
            _buildTextField(email, "Email", textPrimary, textSecondary, surfaceColor, secondaryColor, keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 12),
            // Password
            _buildTextField(password, "Password", textPrimary, textSecondary, surfaceColor, secondaryColor,
                obscureText: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword ? Icons.visibility : Icons.visibility_off,
                    color: textSecondary,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                )),
            const SizedBox(height: 12),
            // Contact
            _buildTextField(contact, "Contact Number", textPrimary, textSecondary, surfaceColor, secondaryColor, keyboardType: TextInputType.phone),
            const SizedBox(height: 12),
            // Organization
            _buildTextField(organization, "Organization / Hospital", textPrimary, textSecondary, surfaceColor, secondaryColor),
            const SizedBox(height: 12),
            // Qualification
            _buildTextField(qualification, "Qualification", textPrimary, textSecondary, surfaceColor, secondaryColor),
            const SizedBox(height: 12),
            // Experience
            _buildTextField(experience, "Years Experience", textPrimary, textSecondary, surfaceColor, secondaryColor, keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            // Bio
            _buildTextField(bio, "Short Bio", textPrimary, textSecondary, surfaceColor, secondaryColor, maxLines: 3),
            const SizedBox(height: 20),
            // Signup Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                onPressed: signupDoctor,
                child: const Text(
                  "Create Doctor Account",
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    Color textColor,
    Color hintColor,
    Color fillColor,
    Color borderColor, {
    bool obscureText = false,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: TextStyle(color: textColor, fontFamily: 'Lato'),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: hintColor),
        filled: true,
        fillColor: fillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: const Color(0xFF6B9080), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        suffixIcon: suffixIcon,
      ),
    );
  }
}
