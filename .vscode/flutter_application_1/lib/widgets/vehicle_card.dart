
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

  // Mengubah objek Vehicle menjadi Map untuk SQLite
  Map<String, dynamic> toMap() {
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

  // Mengubah data SQLite menjadi objek Vehicle
  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle(
      id: map['id'],
      brand: map['brand'],
      model: map['model'],
      year: map['year'],
      plateNumber: map['plateNumber'],
      currentKm: map['currentKm'],
      isPrimary: map['isPrimary'] == 1,
    );
  }
}
