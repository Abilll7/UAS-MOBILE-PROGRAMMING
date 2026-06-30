class AppUser {
  const AppUser({
    required this.uid,
    required this.username,
    required this.vaporistaName,
    required this.branch,
  });

  final String uid;
  final String username;
  final String vaporistaName;
  final String branch;

  // Mengubah data profil dari Firestore menjadi object AppUser yang siap dipakai UI.
  factory AppUser.fromMap({
    required String uid,
    required Map<String, dynamic> data,
  }) {
    return AppUser(
      uid: uid,
      username: (data['username'] as String? ?? '').trim(),
      vaporistaName: (data['vaporistaName'] as String? ?? '').trim(),
      branch: (data['branch'] as String? ?? '').trim(),
    );
  }
}
