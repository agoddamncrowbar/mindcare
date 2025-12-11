import 'package:firebase_database/firebase_database.dart';

class DatabaseService {
  final db = FirebaseDatabase.instance.ref();

  DatabaseReference get postsRef => db.child("posts");
  DatabaseReference get doctorsRef => db.child("doctors");

  Future<void> createPost(String userId, String message) async {
    final key = postsRef.push().key;
    await postsRef.child(key!).set({
      "message": message,
      "reply": "Awaiting doctor response...",
      "timestamp": DateTime.now().millisecondsSinceEpoch,
      "user": userId
    });
  }

  Future<void> updatePostReply(String postKey, String reply) async {
    await postsRef.child(postKey).update({"reply": reply});
  }
}
