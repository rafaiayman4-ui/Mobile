class OperatingHoursModel {
  final int dayOfWeek;
  final bool isClosed;
  final String? openTime;
  final String? closeTime;

  OperatingHoursModel({
    required this.dayOfWeek,
    required this.isClosed,
    this.openTime,
    this.closeTime,
  });

  factory OperatingHoursModel.fromJson(Map<String, dynamic> json) {
    return OperatingHoursModel(
      dayOfWeek: json['day_of_week'] ?? json['dayOfWeek'] ?? 0,
      isClosed: json['is_closed'] == true || json['isClosed'] == true || json['is_closed'] == 1,
      openTime: json['open_time'] ?? json['openTime'],
      closeTime: json['close_time'] ?? json['closeTime'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'day_of_week': dayOfWeek,
      'is_closed': isClosed,
      'open_time': openTime,
      'close_time': closeTime,
    };
  }
}
