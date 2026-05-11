class UserModel {
  final String email;
  final String fullName;
  final String? password;

  UserModel({required this.email, required this.fullName, this.password});

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      email: map['email'] ?? '',
      fullName: map['fullName'] ?? '',
      password: map['password'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'fullName': fullName,
      if (password != null) 'password': password,
    };
  }
}
