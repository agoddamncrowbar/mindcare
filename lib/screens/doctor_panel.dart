import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'login_screen.dart';
import 'post_detail_screen.dart';
import 'doctor_profile_screen.dart';

class DoctorPanel extends StatelessWidget {
  const DoctorPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final db = FirebaseDatabase.instance.ref("posts");
    final currentDoctorUid = FirebaseAuth.instance.currentUser?.uid;

    if (currentDoctorUid == null) {
      return const Center(child: Text("Error: Doctor not logged in."));
    }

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
          "Doctor Panel",
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: primaryColor,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: primaryColor),
            tooltip: "My Profile",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const DoctorProfileScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: primaryColor),
            tooltip: "Logout",
            onPressed: () {
              FirebaseAuth.instance.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<DatabaseEvent>(
        stream: db.onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return Center(
              child: Text(
                "No posts found.",
                style: TextStyle(color: textSecondary),
              ),
            );
          }

          final data = Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
          final entries = data.entries.toList().reversed.toList();

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: entries.length,
            itemBuilder: (context, i) {
              final key = entries[i].key;
              final post = Map<String, dynamic>.from(entries[i].value);
              final comments = post['comments'] != null ? (post['comments'] as Map).length : 0;

              return Card(
                color: surfaceColor,
                margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  title: Text(
                    post["message"],
                    style: const TextStyle(
                      fontFamily: 'Lato',
                      fontWeight: FontWeight.w500,
                      color: textPrimary,
                    ),
                  ),
                  subtitle: Text(
                    comments > 0 ? "$comments active responses" : "No responses yet",
                    style: TextStyle(
                      color: comments > 0 ? Colors.green : textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  trailing: Icon(Icons.chat_bubble_outline, color: secondaryColor),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PostDetailScreen(
                          postKey: key,
                          postData: post,
                          isDoctor: true,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
