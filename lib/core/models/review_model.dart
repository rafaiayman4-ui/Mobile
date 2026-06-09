class ReviewModel {
  final int rating;
  final String? comment;
  final DateTime? createdAt;
  final String? clientName;
  final String? avatarUrl;

  ReviewModel({
    required this.rating,
    this.comment,
    this.createdAt,
    this.clientName,
    this.avatarUrl,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    return ReviewModel(
      rating: json['rating'] ?? 0,
      comment: json['comment'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      clientName: json['client_name'] ?? json['clientName'],
      avatarUrl: json['avatar_url'] ?? json['avatarUrl'],
    );
  }
}
