import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'doctor_profile_screen.dart';
import 'login_screen.dart';
import 'post_detail_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final controller = TextEditingController();
  final db = FirebaseDatabase.instance.ref("posts");

  bool isDoctorUser = false;
  String? currentUserId;

  @override
  void initState() {
    super.initState();
    currentUserId = FirebaseAuth.instance.currentUser?.uid;
    checkDoctor();
  }

  Future<void> checkDoctor() async {
    final uid = currentUserId;
    if (uid == null) return;

    final snap = await FirebaseDatabase.instance.ref("doctors/$uid").get();

    setState(() {
      isDoctorUser = snap.value != null;
    });
  }

  Future<void> createPost() async {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    final key = db.push().key;

    await db.child(key!).set({
      "message": text,
      "reply": "Awaiting doctor response...",
      "doctorUid": null,
      "timestamp": DateTime.now().millisecondsSinceEpoch,
      "user": FirebaseAuth.instance.currentUser?.uid
    });

    controller.clear();
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Theme colors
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
        title: Text(
          "Community Feed",
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 24,
            color: primaryColor,
          ),
        ),
        actions: [
          if (isDoctorUser)
            IconButton(
              icon: const Icon(Icons.person, color: primaryColor),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DoctorProfileScreen()),
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.logout, color: primaryColor),
            onPressed: _logout,
            tooltip: "Logout",
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    style: const TextStyle(color: textPrimary, fontFamily: 'Lato'),
                    decoration: InputDecoration(
                      hintText: "Write your feelings anonymously...",
                      hintStyle: const TextStyle(color: textSecondary),
                      filled: true,
                      fillColor: surfaceColor,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: secondaryColor, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: primaryColor, width: 1.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    onPressed: createPost,
                    child: const Text(
                      "Post",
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
          Expanded(
            child: StreamBuilder<DatabaseEvent>(
              stream: db.onValue,
              builder: (context, snapshot) {
                if (!snapshot.hasData ||
                    snapshot.data!.snapshot.value == null) {
                  return Center(
                    child: Text(
                      "No posts yet.",
                      style: TextStyle(color: textSecondary),
                    ),
                  );
                }

                final data = Map<String, dynamic>.from(
                    snapshot.data!.snapshot.value as Map);

                final entries = data.entries.toList().reversed.toList();

                return ListView.builder(
                  itemCount: entries.length,
                  itemBuilder: (context, i) {
                    final post = Map<String, dynamic>.from(entries[i].value);
                    final postId = entries[i].key;

                    final comments = post['comments'] != null
                        ? (post['comments'] as Map).length
                        : 0;

                    return Card(
                      color: surfaceColor,
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        title: Text(
                          post["message"],
                          style: const TextStyle(
                            fontFamily: 'Lato',
                            fontWeight: FontWeight.w400,
                            color: textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          comments > 0
                              ? "$comments Doctor responses"
                              : "No responses yet",
                          style: TextStyle(
                            color: comments > 0 ? Colors.green : textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PostDetailScreen(
                                postKey: postId,
                                postData: post,
                                isDoctor: isDoctorUser,
                              ),
                            ),
                          );
                        },
                        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: secondaryColor),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
