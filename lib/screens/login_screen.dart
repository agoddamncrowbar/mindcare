import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart'; // Import Google Fonts
import 'feed_screen.dart';
import 'doctor_login_screen.dart';
import 'doctor_signup_screen.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  // --- Color Palette ---
  static const Color primaryGreen = Color(0xFF6B9080); // Sage Green
  static const Color lightGreen = Color(0xFFA4C3B2);   // Soft Mint
  static const Color creamWhite = Color(0xFFF6FFF8);   // Warm White
  static const Color darkText = Color(0xFF2F3E46);     // Dark Charcoal for text

  Future<void> loginAnon(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signInAnonymously();
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const FeedScreen()),
        );
      }
    } catch (e) {
      // Handle error gracefully
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Login failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get screen size to determine layout (Responsive)
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 800;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Row(
        children: [
          // ---------------------------------------------
          // LEFT SIDE: Content (Buttons, Logo, Text)
          // ---------------------------------------------
          Expanded(
            flex: isMobile ? 1 : 1, // On mobile take full width, on web take half
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              color: Colors.white,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start, // Align everything to the left
                children: [
                  // Logo
                  Container(
                    height: 80,
                    width: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        )
                      ],
                      image: const DecorationImage(
                        image: AssetImage('assets/logo.png'),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Title "MindCare"
                  Text(
                    "MindCare",
                    style: GoogleFonts.poppins(
                      fontSize: 42,
                      fontWeight: FontWeight.w700,
                      color: primaryGreen,
                      letterSpacing: -1.0,
                    ),
                  ),
                  
                  // Subtitle
                  Text(
                    "Anonymous Mental Health Support",
                    style: GoogleFonts.lato(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 50),

                  // 1. Anonymous Login Button (Primary)
                  _buildPrimaryButton(
                    label: "Continue Anonymously",
                    icon: Icons.visibility_off_outlined,
                    onPressed: () => loginAnon(context),
                  ),
                  const SizedBox(height: 20),

                  // Divider text
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      "For Professionals",
                      style: GoogleFonts.lato(
                        color: Colors.grey[400],
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),

                  // 2. Doctor Login (Secondary)
                  _buildSecondaryButton(
                    label: "Doctor Login",
                    onPressed: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const DoctorLoginScreen()));
                    },
                  ),
                  const SizedBox(height: 15),

                  // 3. Doctor Signup (Tertiary/Text)
                  _buildTextButton(
                    label: "Create Doctor Account",
                    onPressed: () {
                      Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const DoctorSignupScreen()));
                    },
                  ),
                ],
              ),
            ),
          ),

          // ---------------------------------------------
          // RIGHT SIDE: Image (login.jpg)
          // ---------------------------------------------
          if (!isMobile) // Only show side image on tablets/web/landscape
            Expanded(
              flex: 1,
              child: Container(
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/login.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  // Soft overlay to ensure it looks warm
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Colors.white.withOpacity(0.1), // Fade from white
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // --- Custom Widget Builders for Styling ---

  Widget _buildPrimaryButton({
    required String label, 
    required VoidCallback onPressed, 
    IconData? icon
  }) {
    return SizedBox(
      width: double.infinity, // Full width of the left column container
      height: 55,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0, // Flat modern look
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center, // Center content inside button
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white),
              const SizedBox(width: 10),
            ],
            Text(
              label,
              style: GoogleFonts.lato(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSecondaryButton({required String label, required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryGreen,
          side: const BorderSide(color: lightGreen, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.lato(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildTextButton({required String label, required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: Colors.grey[600],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: GoogleFonts.lato(fontSize: 14),
            ),
            const SizedBox(width: 5),
            const Icon(Icons.arrow_forward, size: 16),
          ],
        ),
      ),
    );
  }
}