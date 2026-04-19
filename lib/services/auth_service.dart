import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  // ── Fetch full user doc from Firestore ──────────────────────────────────
  Future<UserModel?> _fetchUserDoc(User? firebaseUser) async {
    if (firebaseUser == null) return null;
    final doc = await _db.collection('users').doc(firebaseUser.uid).get();
    if (doc.exists) {
      return UserModel.fromFirestore(doc);
    }
    // Fallback: user doc not yet created (e.g. first Google sign-in)
    return UserModel(
      id: firebaseUser.uid,
      name: firebaseUser.displayName ?? 'Utilisateur',
      email: firebaseUser.email ?? '',
      avatarUrl: firebaseUser.photoURL,
    );
  }

  // ── Auth state stream (returns Firestore-enriched UserModel) ────────────
  Stream<UserModel?> get authStateChanges {
    return _firebaseAuth.authStateChanges().asyncMap(_fetchUserDoc);
  }

  Future<UserModel?> getCurrentUserDoc() async {
    return _fetchUserDoc(_firebaseAuth.currentUser);
  }

  // ── Email/password login ─────────────────────────────────────────────────
  Future<UserModel?> login(String email, String password) async {
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _fetchUserDoc(credential.user);
  }

  // ── Google sign-in ───────────────────────────────────────────────────────
  Future<UserModel?> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _firebaseAuth.signInWithCredential(credential);
    final firebaseUser = userCredential.user;

    if (firebaseUser == null) return null;

    // If new Google user: create Firestore doc
    final doc = await _db.collection('users').doc(firebaseUser.uid).get();
    if (!doc.exists) {
      final newUser = UserModel(
        id: firebaseUser.uid,
        name: firebaseUser.displayName ?? 'Utilisateur',
        email: firebaseUser.email ?? '',
        avatarUrl: firebaseUser.photoURL,
      );
      await _db.collection('users').doc(firebaseUser.uid).set(newUser.toMap());
      return newUser;
    }

    return UserModel.fromFirestore(doc);
  }

  // ── Email/password register ──────────────────────────────────────────────
  Future<UserModel?> register(
    String name,
    String email,
    String password,
  ) async {
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await credential.user?.updateDisplayName(name);

    final firebaseUser = credential.user;
    if (firebaseUser == null) return null;

    // Create user document in Firestore
    final newUser = UserModel(
      id: firebaseUser.uid,
      name: name,
      email: email,
      avatarUrl: firebaseUser.photoURL,
    );
    await _db.collection('users').doc(firebaseUser.uid).set(newUser.toMap());

    return newUser;
  }

  Future<void> resetPassword(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  Future<void> updateProfile({String? name, String? photoUrl}) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return;

    if (name != null) await user.updateDisplayName(name);
    if (photoUrl != null) await user.updatePhotoURL(photoUrl);

    final Map<String, dynamic> updates = {};
    if (name != null) updates['name'] = name;
    if (photoUrl != null) updates['avatarUrl'] = photoUrl;

    if (updates.isNotEmpty) {
      await _db.collection('users').doc(user.uid).update(updates);
    }
  }

  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _firebaseAuth.signOut();
  }
}
