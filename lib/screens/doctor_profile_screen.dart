import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'edit_doctor_profile_screen.dart';

class DoctorProfileScreen extends StatelessWidget {
  const DoctorProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final ref = FirebaseDatabase.instance.ref("doctors/$uid");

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
          "Doctor Profile",
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: primaryColor,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit, color: primaryColor),
            tooltip: 'Edit Profile',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const EditDoctorProfileScreen()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder(
        stream: ref.onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              decoration: BoxDecoration(
                color: surfaceColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInfoRow("Name", data["fullName"], textPrimary, textSecondary),
                  _buildInfoRow("Email", data["email"], textPrimary, textSecondary),
                  _buildInfoRow("Contact", data["contact"], textPrimary, textSecondary),
                  _buildInfoRow("Organization", data["organization"], textPrimary, textSecondary),
                  _buildInfoRow("Qualification", data["qualification"], textPrimary, textSecondary),
                  _buildInfoRow("Experience", "${data["yearsExperience"]} years", textPrimary, textSecondary),
                  const SizedBox(height: 12),
                  const Text(
                    "Bio:",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                      fontSize: 18,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data["bio"] ?? "No bio available.",
                    style: const TextStyle(
                      fontSize: 16,
                      fontFamily: 'Lato',
                      color: textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String? value, Color labelColor, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: "$label: ",
              style: TextStyle(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: labelColor,
              ),
            ),
            TextSpan(
              text: value ?? "N/A",
              style: TextStyle(
                fontFamily: 'Lato',
                fontWeight: FontWeight.w400,
                fontSize: 16,
                color: valueColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
