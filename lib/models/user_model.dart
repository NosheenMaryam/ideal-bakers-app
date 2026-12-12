import 'package:firebase_auth/firebase_auth.dart';

// MODEL: the logged in user as our app sees it
class UserModel {
  final String uid;
  final String name;
  final String email;
  final bool emailVerified;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.emailVerified,
  });

  factory UserModel.fromFirebase(User user) {
    return UserModel(
      uid: user.uid,
      name: user.displayName ?? '',
      email: user.email ?? '',
      emailVerified: user.emailVerified,
    );
  }
}
