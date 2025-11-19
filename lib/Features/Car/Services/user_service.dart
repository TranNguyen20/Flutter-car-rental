import 'package:cloud_firestore/cloud_firestore.dart';

import '../Domain/User.dart';

class UserProfileService {
  static final _db = FirebaseFirestore.instance;

  static Future<void> createUser(UserProfile user) async {
    await _db
        .collection(UserProfile.collection)
        .doc(user.id)
        .set(user.toJson());
  }

  static Future<UserProfile?> getUser(String uid) async {
    final doc = await _db.collection(UserProfile.collection).doc(uid).get();
    if (!doc.exists) return null;
    return UserProfile.fromJson(doc.data()!);
  }

  static Future<void> updateUser(UserProfile user) async {
    await _db
        .collection(UserProfile.collection)
        .doc(user.id)
        .update(user.toJson());
  }
}
