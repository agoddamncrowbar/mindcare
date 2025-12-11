import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'view_doctor_profile_screen.dart';

class PostDetailScreen extends StatefulWidget {
  final String postKey;
  final Map postData;
  final bool isDoctor;

  const PostDetailScreen({
    super.key,
    required this.postKey,
    required this.postData,
    this.isDoctor = false,
  });

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen> {
  final commentController = TextEditingController();
  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref();

  Map<String, String>? _currentDoctorProfile;

  @override
  void initState() {
    super.initState();
    if (widget.isDoctor) _fetchDoctorProfile();
  }

  Future<void> _fetchDoctorProfile() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final snapshot = await _dbRef.child('doctors/$uid').get();
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        setState(() {
          _currentDoctorProfile = {
            'fullName': data['fullName'] ?? 'Unknown Doctor',
            'organization': data['organization'] ?? 'Unknown Hospital',
          };
        });
      }
    }
  }

  Future<void> _postComment() async {
    final text = commentController.text.trim();
    if (text.isEmpty || _currentDoctorProfile == null) return;

    final uid = FirebaseAuth.instance.currentUser?.uid;

    await _dbRef.child('posts/${widget.postKey}/comments').push().set({
      'text': text,
      'doctorUid': uid,
      'doctorName': _currentDoctorProfile!['fullName'],
      'hospital': _currentDoctorProfile!['organization'],
      'timestamp': ServerValue.timestamp,
    });

    commentController.clear();
    FocusScope.of(context).unfocus();
  }

  void _editComment(String commentKey, String oldText) {
    final editController = TextEditingController(text: oldText);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Edit Response"),
        content: TextField(
          controller: editController,
          maxLines: 3,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              if (editController.text.trim().isNotEmpty) {
                await _dbRef
                    .child('posts/${widget.postKey}/comments/$commentKey')
                    .update({'text': editController.text.trim()});
                if (mounted) Navigator.pop(ctx);
              }
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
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
          "Discussion",
          style: TextStyle(
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w700,
            fontSize: 22,
            color: primaryColor,
          ),
        ),
      ),
      body: Column(
        children: [
          // Original Post
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: secondaryColor.withOpacity(0.1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Anonymous User asks:",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.postData['message'] ?? "",
                  style: const TextStyle(
                    fontSize: 18,
                    fontFamily: 'Lato',
                    color: textPrimary,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Comments List
          Expanded(
            child: StreamBuilder<DatabaseEvent>(
              stream: _dbRef.child('posts/${widget.postKey}/comments').onValue,
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
                  return Center(
                    child: Text(
                      "No responses yet.",
                      style: TextStyle(color: textSecondary),
                    ),
                  );
                }

                final commentsMap =
                    Map<String, dynamic>.from(snapshot.data!.snapshot.value as Map);
                final commentsList = commentsMap.entries.toList();

                commentsList.sort((a, b) {
                  final t1 = a.value['timestamp'] ?? 0;
                  final t2 = b.value['timestamp'] ?? 0;
                  return t1.compareTo(t2);
                });

                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: commentsList.length,
                  itemBuilder: (context, index) {
                    final key = commentsList[index].key;
                    final data = Map<String, dynamic>.from(commentsList[index].value);
                    final isMe = data['doctorUid'] == FirebaseAuth.instance.currentUser?.uid;

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: isMe ? primaryColor.withOpacity(0.1) : surfaceColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        leading: GestureDetector(
                          onTap: () {
                            if (data['doctorUid'] != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ViewDoctorProfileScreen(doctorUid: data['doctorUid']),
                                ),
                              );
                            }
                          },
                          child: CircleAvatar(
                            backgroundColor: primaryColor,
                            child: const Icon(Icons.local_hospital, color: Colors.white, size: 16),
                          ),
                        ),
                        title: Text(
                          "${data['doctorName']} (${data['hospital']})",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Lato',
                            color: textPrimary,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4.0),
                          child: Text(
                            data['text'] ?? "",
                            style: const TextStyle(color: textSecondary),
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.info_outline),
                              color: secondaryColor,
                              tooltip: 'View Profile',
                              onPressed: () {
                                if (data['doctorUid'] != null) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          ViewDoctorProfileScreen(doctorUid: data['doctorUid']),
                                    ),
                                  );
                                }
                              },
                            ),
                            if (isMe)
                              IconButton(
                                icon: const Icon(Icons.edit),
                                color: primaryColor,
                                tooltip: 'Edit Comment',
                                onPressed: () => _editComment(key, data['text']),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Input Area for Doctors
          if (widget.isDoctor)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: surfaceColor,
                boxShadow: [
                  BoxShadow(color: Colors.grey.shade300, blurRadius: 4, offset: const Offset(0, -2))
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: commentController,
                      style: const TextStyle(color: textPrimary, fontFamily: 'Lato'),
                      decoration: InputDecoration(
                        hintText: "Add your professional opinion...",
                        hintStyle: TextStyle(color: textSecondary),
                        filled: true,
                        fillColor: bgColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: secondaryColor, width: 1.5),
                        ),
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 48,
                    width: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      onPressed: _postComment,
                      child: const Icon(Icons.send, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
