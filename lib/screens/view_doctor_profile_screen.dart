import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class ViewDoctorProfileScreen extends StatelessWidget {
  final String doctorUid;

  const ViewDoctorProfileScreen({
    super.key,
    required this.doctorUid,
  });

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseDatabase.instance.ref("doctors/$doctorUid");

    // Theme Colors
    const primaryColor = Color.fromARGB(255, 0, 255, 145);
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
                  // Name
                  Text(
                    data["fullName"] ?? 'N/A',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins',
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Organization & Contact
                  Row(
                    children: [
                      const Icon(Icons.local_hospital, size: 20, color: primaryColor),
                      const SizedBox(width: 6),
                      Text(
                        data["organization"] ?? 'N/A',
                        style: const TextStyle(
                          fontSize: 16,
                          fontFamily: 'Lato',
                          color: textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.phone, size: 20, color: primaryColor),
                      const SizedBox(width: 6),
                      Text(
                        data["contact"] ?? 'N/A',
                        style: const TextStyle(fontSize: 16, fontFamily: 'Lato', color: textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.school, size: 20, color: primaryColor),
                      const SizedBox(width: 6),
                      Text(
                        data["qualification"] ?? 'N/A',
                        style: const TextStyle(fontSize: 16, fontFamily: 'Lato', color: textSecondary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.work, size: 20, color: primaryColor),
                      const SizedBox(width: 6),
                      Text(
                        "${data["yearsExperience"] ?? '0'} years experience",
                        style: const TextStyle(fontSize: 16, fontFamily: 'Lato', color: textSecondary),
                      ),
                    ],
                  ),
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
                  const SizedBox(height: 6),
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
}
