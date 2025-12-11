// reply_dialog.dart (Updated)

import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <-- New Import

class ReplyDialog extends StatefulWidget {
  final String postKey;
  final String oldReply;

  const ReplyDialog({super.key, required this.postKey, required this.oldReply});

  @override
  State<ReplyDialog> createState() => _ReplyDialogState();
}

class _ReplyDialogState extends State<ReplyDialog> {
  final replyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    replyController.text = widget.oldReply;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Write Doctor Reply"),
      content: TextField(
        controller: replyController,
        maxLines: 5,
        decoration: const InputDecoration(border: OutlineInputBorder()),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () async {
            final db = FirebaseDatabase.instance.ref("posts");
            
            // Get the currently logged-in doctor's UID
            final doctorUid = FirebaseAuth.instance.currentUser?.uid; 
            
            // Check if a doctor is logged in and the reply is not empty
            if (doctorUid == null || replyController.text.trim().isEmpty) {
                // Optionally show an error message
                return;
            }

            // Update the post with the new reply AND the doctor's UID
            await db.child(widget.postKey).update({
              "reply": replyController.text.trim(),
              "doctorUid": doctorUid, // <-- Added doctorUid
            });

            Navigator.pop(context);
          },
          child: const Text("Save"),
        ),
      ],
    );
  }
}