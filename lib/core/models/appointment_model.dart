class AppointmentModel {
  final String id;
  final String? shopId;
  final String? shopName;
  final String? serviceName;
  final String? clientName;
  final String? clientPhone;
  final DateTime startTime;
  final DateTime? endTime;
  final String status;
  final double priceLocked;
  
  double get price => priceLocked;

  AppointmentModel({
    required this.id,
    this.shopId,
    this.shopName,
    this.serviceName,
    this.clientName,
    this.clientPhone,
    required this.startTime,
    this.endTime,
    required this.status,
    required this.priceLocked,
  });

  int get durationMinutes => endTime != null ? endTime!.difference(startTime).inMinutes : 0;

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    return AppointmentModel(
      id: json['id'] ?? '',
      shopId: json['shop_id'] ?? json['shopId'],
      shopName: json['shop_name'] ?? json['shopName'],
      serviceName: json['service_name'] ?? json['serviceName'],
      clientName: json['client_name'] ?? json['clientName'],
      clientPhone: json['client_phone'] ?? json['clientPhone'],
      startTime: json['start_time'] != null 
          ? DateTime.parse(json['start_time']) 
          : DateTime.now(),
      endTime: json['end_time'] != null ? DateTime.parse(json['end_time']) : null,
      status: json['status'] ?? 'UPCOMING',
      priceLocked: double.tryParse((json['price_locked'] ?? json['priceLocked'])?.toString() ?? '') ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'shopId': shopId,
      'shopName': shopName,
      'serviceName': serviceName,
      'clientName': clientName,
      'startTime': startTime.toIso8601String(),
      'status': status,
      'priceLocked': priceLocked,
    };
  }
}
