
class Vehicle {
  final String id;
  String brand;
  String model;
  String year;
  String plateNumber;
  int currentKm;
  bool isPrimary;

  Vehicle({
    required this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.plateNumber,
    required this.currentKm,
    this.isPrimary = false,
  });

  String get fullName => '$brand $model';

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'brand': brand,
      'model': model,
      'year': year,
      'plateNumber': plateNumber,
      'currentKm': currentKm,
      'isPrimary': isPrimary ? 1 : 0,
    };
  }

  factory Vehicle.fromMap(Map<String, Object?> map) {
    return Vehicle(
      id: map['id'] as String,
      brand: map['brand'] as String,
      model: map['model'] as String,
      year: map['year'] as String,
      plateNumber: map['plateNumber'] as String,
      currentKm: map['currentKm'] as int,
      isPrimary: map['isPrimary'] == 1,
    );
  }
}
