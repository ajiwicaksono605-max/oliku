
import 'package:material_ui/material_ui.dart';
import '../models/vehicle.dart';

class GarageScreen extends StatelessWidget {
  final List<Vehicle> vehicles;
  final Future<void> Function(Vehicle) onAdd;
  final Future<void> Function(Vehicle) onEdit;
  final Future<void> Function(String) onDelete;
  final Future<void> Function(String) onSelectPrimary;

  const GarageScreen({
    super.key,
    required this.vehicles,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.onSelectPrimary,
  });

  static const blue = Color(0xFF2563EB);

  Future<void> openVehicleForm(
    BuildContext context, {
    Vehicle? vehicle,
  }) async {
    final brandController =
        TextEditingController(text: vehicle?.brand ?? '');
    final modelController =
        TextEditingController(text: vehicle?.model ?? '');
    final yearController =
        TextEditingController(text: vehicle?.year ?? '');
    final plateController =
        TextEditingController(text: vehicle?.plateNumber ?? '');
    final kmController = TextEditingController(
      text: vehicle?.currentKm.toString() ?? '',
    );

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<Vehicle>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            vehicle == null ? 'Tambah Kendaraan' : 'Edit Kendaraan',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: 400,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    buildField(
                      brandController,
                      'Merek Motor',
                      'Contoh: Honda',
                    ),
                    buildField(
                      modelController,
                      'Tipe Motor',
                      'Contoh: Vario 160',
                    ),
                    buildField(
                      yearController,
                      'Tahun Kendaraan',
                      'Contoh: 2023',
                      number: true,
                    ),
                    buildField(
                      plateController,
                      'Nomor Polisi',
                      'Contoh: B 1234 ABC',
                    ),
                    buildField(
                      kmController,
                      'Kilometer Saat Ini',
                      'Contoh: 10500',
                      number: true,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: blue,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                if (!formKey.currentState!.validate()) return;

                final km = int.tryParse(kmController.text);
                final year = int.tryParse(yearController.text);
                final currentYear = DateTime.now().year;

                if (km == null || km < 0) return;

                if (year == null ||
                    year < 1900 ||
                    year > currentYear + 1) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Tahun kendaraan tidak valid.'),
                    ),
                  );
                  return;
                }

                Navigator.pop(
                  dialogContext,
                  Vehicle(
                    id: vehicle?.id ??
                        DateTime.now().microsecondsSinceEpoch.toString(),
                    brand: brandController.text.trim(),
                    model: modelController.text.trim(),
                    year: yearController.text.trim(),
                    plateNumber: plateController.text.trim(),
                    currentKm: km,
                    isPrimary: vehicle?.isPrimary ?? vehicles.isEmpty,
                  ),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    // brandController.dispose();
    // modelController.dispose();
    // yearController.dispose();
    // plateController.dispose();
    // kmController.dispose();

    if (!context.mounted || result == null) return;

    if (vehicle == null) {
  await onAdd(result);
} else {
  await onEdit(result);
}
  }

  Widget buildField(
    TextEditingController controller,
    String label,
    String hint, {
    bool number = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: number
            ? TextInputType.number
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label wajib diisi';
          }

          if (number && int.tryParse(value.trim()) == null) {
            return 'Masukkan angka yang valid';
          }

          return null;
        },
      ),
    );
  }

  void confirmDelete(BuildContext context, Vehicle vehicle) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Kendaraan?'),
        content: Text(
          'Apakah kamu yakin ingin menghapus ${vehicle.fullName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              onDelete(vehicle.id);
            },
            child: const Text(
              'Hapus',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F8FF),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Garasi Saya',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Kelola semua kendaraan kesayanganmu.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 25),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Kendaraan Saya',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${vehicles.length} Kendaraan',
                    style: const TextStyle(
                      color: blue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              if (vehicles.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.two_wheeler,
                        size: 60,
                        color: blue,
                      ),
                      SizedBox(height: 15),
                      Text(
                        'Belum Ada Kendaraan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Tambahkan motor pertamamu ke garasi Oliku.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),

              ...vehicles.map((vehicle) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 15),
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: vehicle.isPrimary
                          ? blue
                          : const Color(0xFFE5E7EB),
                      width: vehicle.isPrimary ? 1.5 : 1,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDBEAFE),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.two_wheeler,
                              size: 30,
                              color: blue,
                            ),
                          ),
                          const SizedBox(width: 13),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  vehicle.fullName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${vehicle.year} • ${vehicle.plateNumber}',
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'edit') {
                                openVehicleForm(
                                  context,
                                  vehicle: vehicle,
                                );
                              } else if (value == 'delete') {
                                confirmDelete(context, vehicle);
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit Kendaraan'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('Hapus Kendaraan'),
                              ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 18),
                      const Divider(),
                      const SizedBox(height: 10),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Kilometer saat ini',
                            style: TextStyle(color: Colors.grey),
                          ),
                          Text(
                            '${vehicle.currentKm} KM',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: vehicle.isPrimary
                              ? null
                              : () => onSelectPrimary(vehicle.id),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: blue,
                            side: const BorderSide(color: blue),
                          ),
                          child: Text(
                            vehicle.isPrimary
                                ? 'Kendaraan Utama'
                                : 'Jadikan Kendaraan Utama',
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                height: 53,
                child: ElevatedButton.icon(
                  onPressed: () => openVehicleForm(context),
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'Tambah Kendaraan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: blue,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
