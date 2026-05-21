class UserModel {
  final String uid;
  final String email;
  final String username;
  final String? dob;
  final String? phone;

  UserModel({
    required this.uid,
    required this.email,
    required this.username,
    this.dob,
    this.phone,
  });

  factory UserModel.fromFirestore(Map<String, dynamic> data, String uid) {
    return UserModel(
      uid: uid,
      email: data['email'] ?? '',
      username: data['username'] ?? '',
      dob: data['dob'],
      phone: data['phone'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'username': username,
      if (dob != null) 'dob': dob,
      if (phone != null) 'phone': phone,
    };
  }
}
