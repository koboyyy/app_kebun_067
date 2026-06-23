import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LogService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> catatLog({
    required User user,
    required String aksi,
    required String keterangan,
  }) async {
    await _firestore.collection('log_aktivitas').add({
      'uid': user.uid,
      'nama': user.displayName ?? '',
      'email': user.email ?? '',
      'aksi': aksi,
      'keterangan': keterangan,
      'waktu': FieldValue.serverTimestamp(),
    });
  }
}
