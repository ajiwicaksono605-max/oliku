
class ServiceRecord {
  final String id;
  final String vehicleId;
  String serviceType;
  DateTime date;
  int kilometer;
  int cost;
  String notes;

  ServiceRecord({
    required this.id,
    required this.vehicleId,
    required this.serviceType,
    required this.date,
    required this.kilometer,
    required this.cost,
    this.notes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'vehicleId': vehicleId,
      'serviceType': serviceType,
      'date': date.toIso8601String(),
      'kilometer': kilometer,
      'cost': cost,
      'notes': notes,
    };
  }

  factory ServiceRecord.fromMap(Map<String, dynamic> map) {
    return ServiceRecord(
      id: map['id'] as String,
      vehicleId: map['vehicleId'] as String,
      serviceType: map['serviceType'] as String,
      date: DateTime.parse(map['date'] as String),
      kilometer: map['kilometer'] as int,
      cost: map['cost'] as int,
      notes: map['notes'] as String? ?? '',
    );
  }
}
