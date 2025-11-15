import 'dart:async';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '/src/src.dart'; // your utils: toast, isNetworkAvailable, setValue, etc.
import '../internals.dart';

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(),
);

class AuthController extends StateNotifier<AuthState> {
  AuthController() : super(const AuthState(isLoading: true)) {
    _init();
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionReference _users = FirebaseFirestore.instance.collection(
    DbConstants.users,
  );
  StreamSubscription<User?>? _authSubscription;

  // ───────────────────────────────────────────────
  // 🔹 INITIALIZATION & LISTENER
  // ───────────────────────────────────────────────
  Future<void> _init() async {
    final currentUser = _auth.currentUser;
    final localUid = getStringAsync("uid");

    if (currentUser != null && localUid == currentUser.uid) {
      state = state.copyWith(isLoading: false, user: currentUser, error: null);
    } else {
      await removeKey("uid");
      state = state.copyWith(isLoading: false, user: null, error: null);
    }

    _authSubscription = _auth.authStateChanges().listen((user) async {
      if (user != null) {
        await setValue("uid", user.uid);
      } else {
        await removeKey("uid");
      }

      if (mounted) {
        state = state.copyWith(user: user, isLoading: false);
      }
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  //New user Registration
  Future<bool> register({
    required String email,
    required String password,
    required UserModel userModel,
  }) async {
    if (!await _checkNetwork()) return false;

    state = state.copyWith(isLoading: true);
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      await _users.doc(credential.user!.uid).set(userModel.toMap());
      await setValue("uid", credential.user!.uid);

      state = state.copyWith(
        isLoading: false,
        user: credential.user,
        error: null,
      );
      toast("Registration successful ✅");
      return true;
    } on FirebaseAuthException catch (e) {
      _handleAuthError(e);
      return false;
    } catch (e) {
      toast("Registration failed: $e");
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  //login user
  Future<bool> login({required String email, required String password}) async {
    if (!await _checkNetwork()) return false;

    state = state.copyWith(isLoading: true);
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      await setValue("uid", credential.user!.uid);
      state = state.copyWith(
        isLoading: false,
        user: credential.user,
        error: null,
      );

      return true;
    } on FirebaseAuthException catch (e) {
      _handleAuthError(e);
      return false;
    } catch (e) {
      toast("Login failed: $e");
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  //logout user
  Future<bool> logout() async {
    if (!await _checkNetwork()) return false;
    state = state.copyWith(isLoading: true);
    try {
      await _auth.signOut();
      await removeKey("uid");
      state = state.copyWith(isLoading: false, user: null, error: null);
      return true;
    } catch (e) {
      toast("Logout failed: $e");
      state = state.copyWith(isLoading: false, error: "Logout failed: $e");
      return false;
    }
  }

  //update User
  Future<bool> updateUserData({
    required String uid,
    String? name,
    String? email,
    String? mobileNo,
    String? avatarUrl,
  }) async {
    if (!await _checkNetwork()) return false;
    state = state.copyWith(isLoading: true);

    try {
      final Map<String, dynamic> updatedData = {};

      if (name != null) updatedData['name'] = name;
      if (email != null) updatedData['email'] = email;
      if (mobileNo != null) updatedData['mobileNo'] = mobileNo;
      if (avatarUrl != null) updatedData['avatarUrl'] = avatarUrl;

      updatedData['updatedAt'] = DateTime.now();

      final userDoc = _users.doc(uid);
      final snapshot = await userDoc.get();

      if (snapshot.exists) {
        await userDoc.update(updatedData);
      } else {
        await userDoc.set(updatedData, SetOptions(merge: true));
      }

      toast("Profile updated successfully ✅");
      state = state.copyWith(isLoading: false);
      return true;
    } catch (e) {
      toast("Update failed: $e");
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  //profile pic Update
  Future<String?> uploadAvatarImage(String uid) async {
    if (isWeb) {}
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? pickedImage = await picker.pickImage(
        source: ImageSource.gallery,
      );
      print("1");
      if (pickedImage == null) {
        toast("No image selected");
        return null;
      }
      print("2");
      final File file = File(pickedImage.path);
      final ref = FirebaseStorage.instance.ref().child('avatars/$uid.jpg');

      await ref.putFile(file);
      final downloadUrl = await ref.getDownloadURL();
      print("Url : $downloadUrl");

      // Update Firestore immediately
      await _users.doc(uid).update({
        'avatarUrl': downloadUrl,
        'updatedAt': DateTime.now().toIso8601String(),
      });
      print("3");

      toast("Profile image updated ✅");
      return downloadUrl;
    } catch (e) {
      print("Error $e");
      toast("Error uploading image: $e");
      return null;
    }
  }

  // ───────────────────────────────────────────────
  // 🔹 HELPERS
  // ───────────────────────────────────────────────
  void setVerifiedUser(User? user) {
    state = state.copyWith(user: user, isLoading: false, error: null);
  }

  Future<bool> _checkNetwork() async {
    final hasNetwork = await isNetworkAvailable();
    if (!hasNetwork) {
      toast('No internet connection');
      state = state.copyWith(
        isLoading: false,
        error: 'No internet connection ❌',
      );
    }
    return hasNetwork;
  }

  void _handleAuthError(FirebaseAuthException e) {
    String message;
    switch (e.code) {
      case 'weak-password':
        message = 'Password is too weak.';
        break;
      case 'email-already-in-use':
        message = 'An account already exists for this email.';
        break;
      case 'user-not-found':
        message = 'No user found with this email.';
        break;
      case 'wrong-password':
        message = 'Incorrect password.';
        break;
      case 'invalid-email':
        message = 'Invalid email address.';
        break;
      default:
        message = e.message ?? 'Authentication failed.';
    }
    toast(message);
    state = state.copyWith(isLoading: false, error: message);
  }
}
