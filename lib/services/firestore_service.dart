import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> simpanUserJikaBaru(User user) async {
    final docRef = _db.collection('users').doc(user.uid);
    final doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set({
        'uid': user.uid,
        'nama': user.displayName ?? '',
        'email': user.email ?? '',
        'foto': user.photoURL,
        'role': 'anggota',
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<String> getRoleUser() async {
    final user = _auth.currentUser;
    if (user == null) {
      return 'guest';
    }
    final doc = await _db.collection('users').doc(user.uid).get();
    if (!doc.exists) {
      return 'anggota';
    }
    // final data = doc.data() as Map<String, dynamic>;
    // return data['role'] ?? 'anggota';
    return 'admin';
  }

  Future<void> simpanLogAktivitas({
    required String aksi,
    required String keterangan,
  }) async {
    final user = _auth.currentUser;
    await _db.collection('log_aktivitas').add({
      'uid': user?.uid,
      'nama': user?.displayName,
      'email': user?.email,
      'aksi': aksi,
      'keterangan': keterangan,
      'waktu': DateTime.now().toIso8601String(),
    });
  }

  Future<void> tambahKomentarKebun({
    required int kebunId,
    required String komentar,
  }) async {
    final user = _auth.currentUser;
    await _db.collection('komentar_kebun').add({
      'kebun_id': kebunId,
      'uid': user?.uid,
      'nama': user?.displayName,
      'email': user?.email,
      'komentar': komentar,
      'created_at': DateTime.now().toIso8601String(),
    });

    await simpanLogAktivitas(
      aksi: 'Tambah komentar kebun',
      keterangan: 'Komentar ditambahkan pada kebun ID $kebunId',
    );
  }

  Stream<QuerySnapshot> streamKomentarKebun(int kebunId) {
    return _db
        .collection('komentar_kebun')
        .where('kebun_id', isEqualTo: kebunId)
        .snapshots();
  }

  Stream<QuerySnapshot> streamLogAktivitas() {
    return _db
        .collection('log_aktivitas')
        .orderBy('waktu', descending: true)
        .snapshots();
  }

  Future<void> verifikasiKebun({
    required int kebunId,
    required String status,
    required String catatan,
  }) async {
    final user = _auth.currentUser;
    await _db.collection('verifikasi_kebun').doc(kebunId.toString()).set({
      'kebun_id': kebunId,
      'status': status,
      'catatan': catatan,
      'verifikator': user?.displayName,
      'email': user?.email,
      'updated_at': DateTime.now().toIso8601String(),
    });

    await simpanLogAktivitas(
      aksi: 'Verifikasi kebun',
      keterangan: 'Kebun ID $kebunId diberi status $status',
    );
  }

  Future<int> getJumlahUser() async {
    try {
      final snapshot = await _db.collection('users').get();
      return snapshot.docs.length;
    } catch (_) {
      return 0;
    }
  }

  Future<int> getJumlahKomentar() async {
    try {
      final snapshot = await _db.collection('komentar_kebun').get();
      return snapshot.docs.length;
    } catch (_) {
      return 0;
    }
  }

  Future<int> getJumlahVerifikasi() async {
    try {
      final snapshot = await _db.collection('verifikasi_kebun').get();
      return snapshot.docs.length;
    } catch (_) {
      return 0;
    }
  }
}

