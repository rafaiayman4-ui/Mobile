class StaffModel {
  final String userId;
  final String fullName;
  final String email;
  final String role;
  final String? avatarUrl;
  final String? staffId;

  StaffModel({
    required this.userId,
    required this.fullName,
    required this.email,
    required this.role,
    this.avatarUrl,
    this.staffId,
  });

  factory StaffModel.fromJson(Map<String, dynamic> json) {
    return StaffModel(
      userId: json['id'] ?? '',
      fullName: json['full_name'] ?? json['fullName'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? 'BARBER',
      avatarUrl: json['avatar_url'] ?? json['avatarUrl'],
      staffId: json['staff_id'] ?? json['staffId'],
    );
  }

  bool get isOwner => role == 'OWNER';
}
