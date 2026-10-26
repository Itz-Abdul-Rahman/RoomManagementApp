import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '/src/src.dart';

final userProviderController =
    StateNotifierProvider<UsersController, UserModel?>((ref) {
      return UsersController();
    });

class UsersController extends StateNotifier<UserModel?> {
  UsersController() : super(null);
  final CollectionReference usersRef = FirebaseFirestore.instance.collection(
    DbConstants.users,
  );

  final uid = FirebaseAuth.instance.currentUser!.uid;

  Future<List<UserModel>> fetchAllUsers() async {
    try {
      final snapshot = await usersRef.get();
      return snapshot.docs
          .map(
            (doc) =>
                UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    } catch (e) {
      log("Error fetching users: $e");
      return [];
    }
  }

  Future<UserModel?> fetchUser(String uid) async {
    if (uid.isEmpty) {
      return null;
    }
    if (await _checkNetwork()) {
      try {
        final doc = await usersRef.doc(uid).get();
        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          state = null;
          UserModel user = UserModel.fromMap(data, uid);
          state = user;
          return state;
        } else {
          toast(" User not found");
          return null;
        }
      } catch (e) {
        log('Error fetching data: $e');
        return null;
      }
    } else {
      toast("Internet not available");
      return null;
    }
  }

  Future<bool> updateUserData({required UserModel updatedUser}) async {
    if (!await _checkNetwork()) return false;

    try {
      final userDoc = usersRef.doc(uid);
      final snapshot = await userDoc.get();

      if (snapshot.exists) {
        await userDoc.update(updatedUser.toMap());
        state = updatedUser.copyWith(updatedAt: DateTime.now());
      }

      toast("Profile updated successfully ✅");
      return true;
    } catch (e) {
      toast("Update failed: $e");
      return false;
    }
  }

  Future<String?> uploadImage(XFile imageFile) async {
    try {
      final storageRef = FirebaseStorage.instance.ref().child(
        "images/$uid/${DateTime.now().millisecondsSinceEpoch}.jpg",
      );

      // Upload file
      await storageRef.putFile(File(imageFile.path));

      // Get download URL
      final downloadUrl = await storageRef.getDownloadURL();
      if (downloadUrl.isNotEmpty) {
        await usersRef.doc(uid).update({'avatarUrl': downloadUrl});
        state = state!.copyWith(avatarUrl: downloadUrl);
      }
      return downloadUrl;
    } catch (e) {
      print("Upload error: $e");
      return null;
    }
  }

  removeAvatar() async {
    try {
      await usersRef.doc(uid).update({'avatarUrl': null});
      state = state!.copyWith(avatarUrl: "");
    } catch (e) {
      toast("Avatar didn't Remove");
    }
  }

  Future<bool> _checkNetwork() async {
    final hasNetwork = await isNetworkAvailable();
    if (!hasNetwork) {
      toast('No internet connection');
    }
    return hasNetwork;
  }
}
