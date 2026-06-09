import 'package:flutter/material.dart';

// Algerian wilayas (cities)
const List<String> algerianCities = [
  'Algiers',
  'Oran',
  'Constantine',
  'Annaba',
  'Blida',
  'Batna',
  'Djelfa',
  'Setif',
  'Sidi Bel Abbes',
  'Biskra',
  'Tebessa',
  'El Oued',
  'Skikda',
  'Bejaia',
  'Tiaret',
];

// Barbershop Specialties
const List<String> mockSpecialties = [
  'Fade',
  'Beard',
  'Kids',
  'Hot Shave',
  'Color',
];

class MockShop {
  final String id;
  final String name;
  final String ownerName;
  final String phone;
  final String city;
  final String district;
  final double rating;
  final int reviewCount;
  final List<String> specialties;
  final String status; // 'active', 'pending', 'rejected'
  final String imageUrl;
  final String bio;
  final int chairs;

  MockShop({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.phone,
    required this.city,
    required this.district,
    required this.rating,
    required this.reviewCount,
    required this.specialties,
    required this.status,
    required this.imageUrl,
    required this.bio,
    required this.chairs,
  });
}

class MockService {
  final String id;
  final String shopId;
  final String name;
  final double price; // in DZD
  final int durationMinutes;

  MockService({
    required this.id,
    required this.shopId,
    required this.name,
    required this.price,
    required this.durationMinutes,
  });
}

class MockAppointment {
  final String id;
  final String clientId;
  final String shopId;
  final String shopName;
  final String serviceName;
  final String barberName;
  final DateTime startTime;
  final String status; // 'upcoming', 'past', 'completed', 'cancelled'
  final double price;

  MockAppointment({
    required this.id,
    required this.clientId,
    required this.shopId,
    required this.shopName,
    required this.serviceName,
    required this.barberName,
    required this.startTime,
    required this.status,
    required this.price,
  });
}

// --- MOCK DATA INSTANCES ---

final List<MockShop> mockShops = [
  MockShop(
    id: 's1',
    name: 'Fade Masters',
    ownerName: 'Ahmed Brahimi',
    phone: '0550123456',
    city: 'Algiers',
    district: 'Didouche Mourad',
    rating: 4.8,
    reviewCount: 142,
    specialties: ['Fade', 'Beard'],
    status: 'active',
    imageUrl: 'https://images.unsplash.com/photo-1585747860715-2ba37e788b70?w=800',
    bio: 'The best fade in the capital. Expertise and precision.',
    chairs: 4,
  ),
  MockShop(
    id: 's2',
    name: 'Oran Grooming Co.',
    ownerName: 'Yacine Ziani',
    phone: '0661987654',
    city: 'Oran',
    district: 'Front de Mer',
    rating: 4.9,
    reviewCount: 88,
    specialties: ['Fade', 'Hot Shave', 'Color'],
    status: 'active',
    imageUrl: 'https://images.unsplash.com/photo-1621605815841-aa88c82b0ad1?w=800',
    bio: 'Modern grooming in the heart of Oran.',
    chairs: 3,
  ),
  MockShop(
    id: 's3',
    name: 'Constantine Traditional',
    ownerName: 'Karim Mansouri',
    phone: '0770445566',
    city: 'Constantine',
    district: 'Sidi M\'Cid',
    rating: 4.7,
    reviewCount: 210,
    specialties: ['Kids', 'Hot Shave'],
    status: 'active',
    imageUrl: 'https://images.unsplash.com/photo-1503951914875-452162b0f3f1?w=800',
    bio: 'The art of traditional Constantine shaving.',
    chairs: 2,
  ),
  MockShop(
    id: 's4',
    name: 'The El Oued Barber',
    ownerName: 'Omar Souf',
    phone: '0540112233',
    city: 'El Oued',
    district: 'Centre Ville',
    rating: 4.6,
    reviewCount: 52,
    specialties: ['Fade', 'Beard'],
    status: 'pending',
    imageUrl: 'https://images.unsplash.com/photo-1622286332618-f2803b9c47c3?w=800',
    bio: 'Professional haircutting in the city of a thousand domes.',
    chairs: 3,
  ),
  MockShop(
    id: 's5',
    name: 'Annaba Sharp Cuts',
    ownerName: 'Malik Belhadj',
    phone: '0662334455',
    city: 'Annaba',
    district: 'Cours de la Révolution',
    rating: 4.5,
    reviewCount: 75,
    specialties: ['Fade', 'Kids', 'Color'],
    status: 'active',
    imageUrl: 'https://images.unsplash.com/photo-1599351431202-1e0f0131899a?w=800',
    bio: 'Stylist barber for all generations.',
    chairs: 5,
  ),
  MockShop(
    id: 's6',
    name: 'Blida Barber Studio',
    ownerName: 'Samy Mitidja',
    phone: '0555667788',
    city: 'Blida',
    district: 'Place d\'Armes',
    rating: 4.8,
    reviewCount: 110,
    specialties: ['Fade', 'Beard', 'Hot Shave'],
    status: 'active',
    imageUrl: 'https://images.unsplash.com/photo-1532710093739-9470acff878f?w=800',
    bio: 'The cleanest fades in the city of roses.',
    chairs: 4,
  ),
];

final List<MockService> mockServices = [
  // Shop 1
  MockService(id: 'ser1', shopId: 's1', name: 'Simple Fade', price: 800.0, durationMinutes: 30),
  MockService(id: 'ser2', shopId: 's1', name: 'Beard + Hot Towel', price: 600.0, durationMinutes: 20),
  MockService(id: 'ser3', shopId: 's1', name: 'Full Cut (Hair + Beard)', price: 1200.0, durationMinutes: 50),
  // Shop 2
  MockService(id: 'ser4', shopId: 's2', name: 'Coupe aux Ciseaux', price: 1000.0, durationMinutes: 40),
  MockService(id: 'ser5', shopId: 's2', name: 'Coloration', price: 1500.0, durationMinutes: 60),
  MockService(id: 'ser6', shopId: 's2', name: 'Rasage à l\'ancienne', price: 700.0, durationMinutes: 25),
  // ... more for other shops can be added or filtered in providers
];

final List<MockAppointment> mockAppointmentsData = [
  // Client's appointments (Mock User ID: 'u-client-1')
  MockAppointment(
    id: 'ap1',
    clientId: 'u-client-1',
    shopId: 's1',
    shopName: 'Fade Masters',
    serviceName: 'Simple Fade',
    barberName: 'Ahmed Brahimi',
    startTime: DateTime.now().add(const Duration(days: 1, hours: 10)),
    status: 'upcoming',
    price: 800.0,
  ),
  MockAppointment(
    id: 'ap2',
    clientId: 'u-client-1',
    shopId: 's2',
    shopName: 'Oran Grooming Co.',
    serviceName: 'Coloration',
    barberName: 'Yacine Ziani',
    startTime: DateTime.now().add(const Duration(days: 3, hours: 15)),
    status: 'upcoming',
    price: 1500.0,
  ),
  MockAppointment(
    id: 'ap3',
    clientId: 'u-client-1',
    shopId: 's6',
    shopName: 'Blida Barber Studio',
    serviceName: 'Beard + Hot Towel',
    barberName: 'Samy Mitidja',
    startTime: DateTime.now().subtract(const Duration(days: 10)),
    status: 'past',
    price: 600.0,
  ),
  // Barber's dashboard bookings (Mock Barber Shop ID: 's1')
  MockAppointment(
    id: 'ba1',
    clientId: 'u-client-2',
    shopId: 's1',
    shopName: 'Fade Masters',
    serviceName: 'Dégradé Simple',
    barberName: 'Ahmed Brahimi',
    startTime: DateTime.now().add(const Duration(hours: 2)),
    status: 'upcoming',
    price: 800.0,
  ),
  MockAppointment(
    id: 'ba2',
    clientId: 'u-client-3',
    shopId: 's1',
    shopName: 'Fade Masters',
    serviceName: 'Full Cut',
    barberName: 'Ahmed Brahimi',
    startTime: DateTime.now().add(const Duration(hours: 4)),
    status: 'upcoming',
    price: 1200.0,
  ),
];

// Stats for Barber Dashboard (Shop s1)
const Map<String, dynamic> mockBarberStats = {
  'todayCount': 5,
  'weekCount': 28,
  'pendingRequests': 0,
  'revenueToday': 4500.0,
  'revenueMonth': 125000.0,
  'uniqueClients': 120,
  'topServices': [
    {'name': 'Simple Fade', 'count': 42},
    {'name': 'Full Cut', 'count': 18},
    {'name': 'Beard + Towel', 'count': 15},
  ],
};

