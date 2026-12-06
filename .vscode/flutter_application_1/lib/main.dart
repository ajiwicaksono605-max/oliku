import 'package:material_ui/material_ui.dart';

import 'models/vehicle.dart';
import 'database/database_helper.dart';
import 'screens/home_screen.dart';
import 'screens/garage_screen.dart';
import 'screens/history_screen.dart';
import 'theme/app_theme.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.instance.initialize();

  runApp(const OlikuApp());
}

class OlikuApp extends StatelessWidget {
  const OlikuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Oliku',
      theme: AppTheme.lightTheme,
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;
  int monthlyExpense = 0;

  final List<Vehicle> vehicles = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadVehicles();
    loadMonthlyExpense();
  }

  // Memuat kendaraan dari SQLite
  Future<void> loadVehicles() async {
    try {
      var data = await DatabaseHelper.instance.getVehicles();

      // Data awal hanya dibuat jika database masih kosong.
      // Ini mempertahankan contoh kendaraan Honda pada instalasi pertama.
      if (data.isEmpty) {
        final initialVehicle = Vehicle(
          id: '1',
          brand: 'Honda',
          model: 'Vario 160',
          year: '2023',
          plateNumber: 'B 1234 OLI',
          currentKm: 10500,
          isPrimary: true,
        );

        await DatabaseHelper.instance.insertVehicle(initialVehicle);

        data = await DatabaseHelper.instance.getVehicles();
      }

      if (!mounted) return;

      setState(() {
        vehicles
          ..clear()
          ..addAll(data);
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memuat kendaraan: $e')));
    }
  }

  Vehicle? get primaryVehicle {
    for (final vehicle in vehicles) {
      if (vehicle.isPrimary) return vehicle;
    }

    return vehicles.isEmpty ? null : vehicles.first;
  }

  // Menambahkan kendaraan
  Future<void> addVehicle(Vehicle vehicle) async {
    try {
      final newVehicle = vehicle;

      if (vehicles.isEmpty) {
        newVehicle.isPrimary = true;
      }

      await DatabaseHelper.instance.insertVehicle(newVehicle);

      if (!mounted) return;

      setState(() {
        for (final item in vehicles) {
          if (newVehicle.isPrimary) {
            item.isPrimary = false;
          }
        }

        vehicles.add(newVehicle);
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menambahkan kendaraan: $e')),
      );
    }
  }

  // Mengedit kendaraan
  Future<void> editVehicle(Vehicle updatedVehicle) async {
    try {
      await DatabaseHelper.instance.updateVehicle(updatedVehicle);

      if (!mounted) return;

      setState(() {
        final index = vehicles.indexWhere(
          (vehicle) => vehicle.id == updatedVehicle.id,
        );

        if (index != -1) {
          if (updatedVehicle.isPrimary) {
            for (final vehicle in vehicles) {
              vehicle.isPrimary = false;
            }
          }

          vehicles[index] = updatedVehicle;
        }
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mengedit kendaraan: $e')));
    }
  }

  // Menghapus kendaraan
  Future<void> deleteVehicle(String id) async {
    try {
      final wasPrimary = vehicles.any(
        (vehicle) => vehicle.id == id && vehicle.isPrimary,
      );

      await DatabaseHelper.instance.deleteVehicle(id);

      if (wasPrimary && vehicles.length > 1) {
        final nextVehicle = vehicles.firstWhere((vehicle) => vehicle.id != id);

        await DatabaseHelper.instance.setPrimaryVehicle(nextVehicle.id);
      }

      if (!mounted) return;

      setState(() {
        vehicles.removeWhere((vehicle) => vehicle.id == id);

        if (wasPrimary && vehicles.isNotEmpty) {
          for (final vehicle in vehicles) {
            vehicle.isPrimary = vehicle.id == vehicles.first.id;
          }
        }
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus kendaraan: $e')));
    }
  }

  // Memilih kendaraan utama
  Future<void> selectPrimary(String id) async {
    try {
      await DatabaseHelper.instance.setPrimaryVehicle(id);

      if (!mounted) return;

      setState(() {
        for (final vehicle in vehicles) {
          vehicle.isPrimary = vehicle.id == id;
        }
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih kendaraan utama: $e')),
      );
    }
  }

  // Menambahkan kilometer
  void addKilometer() {
    final vehicle = primaryVehicle;

    if (vehicle == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tambahkan kendaraan terlebih dahulu.')),
      );
      return;
    }

    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Tambah Kilometer'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Masukkan KM terbaru',
              suffixText: 'KM',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                final newKm = int.tryParse(controller.text);

                if (newKm == null || newKm <= vehicle.currentKm) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('KM harus lebih besar dari KM sebelumnya.'),
                    ),
                  );
                  return;
                }

                final updatedVehicle = Vehicle(
                  id: vehicle.id,
                  brand: vehicle.brand,
                  model: vehicle.model,
                  year: vehicle.year,
                  plateNumber: vehicle.plateNumber,
                  currentKm: newKm,
                  isPrimary: vehicle.isPrimary,
                );

                try {
                  await DatabaseHelper.instance.updateVehicle(updatedVehicle);

                  if (!mounted) return;

                  setState(() {
                    final index = vehicles.indexWhere(
                      (v) => v.id == vehicle.id,
                    );

                    if (index != -1) {
                      vehicles[index] = updatedVehicle;
                    }
                  });

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }

                  try {
                    final latestOil = await DatabaseHelper.instance
                        .getLatestOilChange(vehicle.id);
                    if (latestOil != null) {
                      await NotificationService.instance.checkOilReminder(
                        latestOilChange: latestOil,
                        currentKm: newKm,
                      );
                    }
                  } catch (e) {
                    if (!mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Gagal memeriksa pengingat servis: $e'),
                      ),
                    );
                  }
                } catch (e) {
                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menyimpan kilometer: $e')),
                  );
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    ).then((_) => controller.dispose());
  }

  Future<void> loadMonthlyExpense() async {
    try {
      final total = await DatabaseHelper.instance.getMonthlyExpense();

      if (!mounted) return;

      setState(() {
        monthlyExpense = total;
      });
    } catch (e) {
      debugPrint('Gagal memuat pengeluaran: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final vehicle = primaryVehicle;

    final pages = [
      HomeScreen(
        vehicleId: vehicle?.id,
        currentKm: vehicle?.currentKm ?? 0,
        onAddKm: addKilometer,
        monthlyExpense: monthlyExpense,
      ),
      HistoryScreen(vehicle: vehicle),
      const PlaceholderPage(
        title: 'Eksplor',
        icon: Icons.explore_outlined,
        description: 'Tips perawatan dan informasi otomotif.',
      ),
      GarageScreen(
        vehicles: vehicles,
        onAdd: addVehicle,
        onEdit: editVehicle,
        onDelete: deleteVehicle,
        onSelectPrimary: selectPrimary,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });

          // Perbarui pengeluaran ketika kembali ke Home.
          if (index == 0) {
            loadMonthlyExpense();
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            selectedIcon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Eksplor',
          ),
          NavigationDestination(
            icon: Icon(Icons.garage_outlined),
            selectedIcon: Icon(Icons.garage),
            label: 'Garasi',
          ),
        ],
      ),
    );
  }
}

class PlaceholderPage extends StatelessWidget {
  final String title;
  final IconData icon;
  final String description;

  const PlaceholderPage({
    super.key,
    required this.title,
    required this.icon,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 65, color: const Color(0xFF2563EB)),
          const SizedBox(height: 15),
          Text(
            title,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(description, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
