import 'service_model.dart';

class ShopModel {
  final String id;
  final String name;
  final String? bio;
  final String? city;
  final String? district;
  final int chairs;
  final String status;
  final double rating;
  final int reviewCount;
  final String? imageUrl;
  final List<String> specialties;
  final bool isOpen;
  final List<ServiceModel>? services;
  final List<String> images;

  ShopModel({
    required this.id,
    required this.name,
    this.bio,
    this.city,
    this.district,
    this.chairs = 1,
    required this.status,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.imageUrl,
    this.specialties = const [],
    this.isOpen = false,
    this.services,
    this.images = const [],
  });

  factory ShopModel.fromJson(Map<String, dynamic> json) {
    return ShopModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      bio: json['bio'],
      city: json['city'],
      district: json['district'],
      chairs: json['chairs'] ?? 1,
      status: json['status'] ?? 'PENDING',
      rating: double.tryParse(json['rating']?.toString() ?? '') ?? 0.0,
      reviewCount: json['review_count'] ?? json['reviewCount'] ?? 0,
      imageUrl: json['image_url'] ?? json['imageUrl'],
      specialties: json['specialties'] != null 
          ? List<String>.from(json['specialties']) 
          : [],
      isOpen: json['is_open'] == true || json['isOpen'] == true,
      services: json['services'] != null
          ? (json['services'] as List).map((s) => ServiceModel.fromJson(s)).toList()
          : null,
      images: json['images'] is List
          ? (json['images'] as List)
              .map((e) => (e is Map ? e['url'] : null) ?? '')
              .where((u) => u != null && (u as String).isNotEmpty)
              .cast<String>()
              .toList()
          : const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'bio': bio,
      'city': city,
      'district': district,
      'chairs': chairs,
      'status': status,
      'rating': rating,
      'reviewCount': reviewCount,
      'imageUrl': imageUrl,
      'specialties': specialties,
      'isOpen': isOpen,
    };
  }
}
