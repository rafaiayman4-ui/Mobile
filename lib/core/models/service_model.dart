class ServiceModel {
  final String id;
  final String shopId;
  final String name;
  final double price;
  final int durationMinutes;
  final bool isActive;

  ServiceModel({
    required this.id,
    this.shopId = '',
    required this.name,
    required this.price,
    required this.durationMinutes,
    this.isActive = true,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'] ?? '',
      shopId: json['shop_id'] ?? json['shopId'] ?? '',
      name: json['name'] ?? '',
      price: double.tryParse(json['price']?.toString() ?? '') ?? 0.0,
      durationMinutes: json['duration_minutes'] ?? json['durationMinutes'] ?? 0,
      isActive: json['is_active'] == true || json['isActive'] == true || json['is_active'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shopId': shopId,
      'name': name,
      'price': price,
      'durationMinutes': durationMinutes,
      'isActive': isActive,
    };
  }
}
