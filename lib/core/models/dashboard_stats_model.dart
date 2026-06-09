import 'appointment_model.dart';

class ServiceStatModel {
  final String name;
  final int count;

  ServiceStatModel({required this.name, required this.count});

  factory ServiceStatModel.fromJson(Map<String, dynamic> json) {
    return ServiceStatModel(
      name: json['name'] ?? '',
      count: json['count'] ?? 0,
    );
  }
}

class DashboardStatsModel {
  final int todayCount;
  final int weekCount;
  final int pendingRequests;
  final double revenueToday;
  final double revenueMonth;
  final int uniqueClients;
  final bool isOpen;
  final List<AppointmentModel> recentAppointments;
  final List<ServiceStatModel> topServices;

  DashboardStatsModel({
    required this.todayCount,
    required this.weekCount,
    required this.pendingRequests,
    required this.revenueToday,
    required this.revenueMonth,
    required this.uniqueClients,
    required this.isOpen,
    required this.recentAppointments,
    required this.topServices,
  });

  factory DashboardStatsModel.fromJson(Map<String, dynamic> json) {
    return DashboardStatsModel(
      todayCount: json['todayCount'] ?? 0,
      weekCount: json['weekCount'] ?? 0,
      pendingRequests: json['pendingRequests'] ?? 0,
      revenueToday: double.tryParse(json['revenueToday']?.toString() ?? '') ?? 0.0,
      revenueMonth: double.tryParse(json['revenueMonth']?.toString() ?? '') ?? 0.0,
      uniqueClients: json['uniqueClients'] ?? 0,
      isOpen: json['isOpen'] ?? false,
      recentAppointments: json['recentAppointments'] != null
          ? (json['recentAppointments'] as List)
              .map((a) => AppointmentModel.fromJson(a))
              .toList()
          : [],
      topServices: json['topServices'] != null
          ? (json['topServices'] as List)
              .map((s) => ServiceStatModel.fromJson(s))
              .toList()
          : [],
    );
  }
}
