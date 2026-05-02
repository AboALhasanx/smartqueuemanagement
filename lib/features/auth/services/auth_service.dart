import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../../../core/constants/app_constants.dart';

/// Wraps Firebase Authentication and manages the Firestore user document.
class AuthService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  // ---------------------------------------------------------------------------
  // Auth state stream
  // ---------------------------------------------------------------------------
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  // ---------------------------------------------------------------------------
  // Sign up with email & password
  // ---------------------------------------------------------------------------
  Future<UserModel> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = credential.user!;

    // Update display name on Firebase Auth profile
    await user.updateDisplayName(displayName);

    final userModel = UserModel(
      uid: user.uid,
      displayName: displayName,
      email: email,
      createdAt: DateTime.now(),
    );

    // Persist user doc in Firestore
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(user.uid)
        .set(userModel.toMap());

    return userModel;
  }

  // ---------------------------------------------------------------------------
  // Sign in with email & password
  // ---------------------------------------------------------------------------
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _fetchUserModel(credential.user!.uid);
  }

  // ---------------------------------------------------------------------------
  // Sign out
  // ---------------------------------------------------------------------------
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // ---------------------------------------------------------------------------
  // Fetch UserModel from Firestore (or build from Auth profile as fallback)
  // ---------------------------------------------------------------------------
  Future<UserModel> _fetchUserModel(String uid) async {
    final doc =
        await _firestore.collection(AppConstants.usersCollection).doc(uid).get();
    if (doc.exists && doc.data() != null) {
      return UserModel.fromMap(uid, doc.data()!);
    }
    // Fallback: build from Auth user
    final user = _auth.currentUser;
    return UserModel(
      uid: uid,
      displayName: user?.displayName ?? '',
      email: user?.email ?? '',
      createdAt: DateTime.now(),
    );
  }
}
