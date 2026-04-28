import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:event_manager/models/user.model.dart';

class UserUtils {
  static final _db = FirebaseFirestore.instance;
  static final _collection = _db.collection('users');

  // Récupérer un utilisateur par son ID
  static Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _collection.doc(userId).get();
      if (!doc.exists) return null;
      
      return UserModel.fromMap({
        'id': doc.id,
        ...doc.data() as Map<String, dynamic>
      });
    } on FirebaseException catch (e) {
      throw Exception('Erreur Firestore : ${e.message}');
    }
  }

  // Récupérer plusieurs utilisateurs par leurs IDs
  static Future<List<UserModel>> getUsersByIds(List<String> userIds) async {
    if (userIds.isEmpty) return [];
    
    try {
      final query = await _collection
          .where(FieldPath.documentId, whereIn: userIds.take(10).toList())
          .get();
      
      return query.docs
          .map((doc) => UserModel.fromMap({
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>
              }))
          .toList();
    } on FirebaseException catch (e) {
      throw Exception('Erreur Firestore : ${e.message}');
    }
  }

  // Stream pour écouter les changements d'un utilisateur
  static Stream<UserModel?> getUserStream(String userId) {
    return _collection
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists 
            ? UserModel.fromMap({
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>
              })
            : null);
  }
}
