class UserProfile {
  static const collection = 'users';

  final String id;
  final String userName;
  final String email;
  final String telephone;
  final String? address;
  final String? drivingLicense;

  UserProfile({
    required this.id,
    required this.userName,
    required this.email,
    required this.telephone,
    this.address,
    this.drivingLicense,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userName': userName,
      'email': email,
      'telephone': telephone,
      'address': address,
      'drivingLicense': drivingLicense,
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'],
      userName: json['userName'],
      email: json['email'],
      telephone: json['telephone'],
      address: json['address'],
      drivingLicense: json['drivingLicense'],
    );
  }
}
