import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService._();

  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Mengirim perubahan status login/logout user dari Firebase Auth.
  static Stream<User?> authStateChanges() => _auth.authStateChanges();

  // Mengambil user yang sedang login saat ini, jika ada.
  static User? get currentUser => _auth.currentUser;

  // Merapikan username agar konsisten: tanpa spasi depan/belakang dan huruf kecil.
  static String normalizeUsername(String username) {
    return username.trim().toLowerCase();
  }

  // Mengubah username menjadi email internal agar bisa dipakai oleh Firebase Auth.
  static String usernameToEmail(String username) {
    return '${normalizeUsername(username)}@abivapestore.app';
  }

  // Mengambil profil user dari collection users berdasarkan uid secara realtime.
  static Stream<DocumentSnapshot<Map<String, dynamic>>> userProfileStream(
    String uid,
  ) {
    return _firestore.collection('users').doc(uid).snapshots();
  }

  // Melakukan login menggunakan username dan password.
  static Future<void> signIn({
    required String username,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: usernameToEmail(username),
      password: password,
    );
  }

  // Membuat akun baru di Firebase Auth dan menyimpan profil tambahan ke Firestore.
  static Future<void> signUp({
    required String username,
    required String vaporistaName,
    required String branch,
    required String password,
  }) async {
    final normalizedUsername = normalizeUsername(username);
    final credential = await _auth.createUserWithEmailAndPassword(
      email: usernameToEmail(normalizedUsername),
      password: password,
    );

    try {
      await _firestore.collection('users').doc(credential.user!.uid).set({
        'username': normalizedUsername,
        'vaporistaName': vaporistaName.trim(),
        'branch': branch.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      await credential.user?.delete();
      rethrow;
    }
  }

  // Mengeluarkan user dari sesi login Firebase.
  static Future<void> signOut() async {
    await _auth.signOut();
  }
}
