
import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../models/service_record.dart';
import '../models/vehicle.dart';

class HistoryScreen extends StatefulWidget {
  final Vehicle? vehicle;

  const HistoryScreen({
    super.key,
    required this.vehicle,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<ServiceRecord> records = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadRecords();
  }

  @override
  void didUpdateWidget(covariant HistoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.vehicle?.id != widget.vehicle?.id) {
      loadRecords();
    }
  }

  Future<void> loadRecords() async {
    setState(() => isLoading = true);

    try {
      final data = await DatabaseHelper.instance.getServiceRecords(
        vehicleId: widget.vehicle?.id,
      );

      if (!mounted) return;

      setState(() {
        records = data;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => isLoading = false);
      showMessage('Gagal memuat riwayat servis: $e');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String formatCurrency(int value) {
    final formatted = value.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]}.',
    );

    return 'Rp $formatted';
  }

  Future<void> openForm({ServiceRecord? record}) async {
    final vehicle = widget.vehicle;

    if (vehicle == null) return;

    final result = await showDialog<ServiceRecord>(
      context: context,
      builder: (context) => ServiceFormDialog(
        vehicle: vehicle,
        record: record,
      ),
    );

    if (result == null) return;

    try {
      if (record == null) {
        await DatabaseHelper.instance.insertServiceRecord(result);
        showMessage('Riwayat servis berhasil ditambahkan.');
      } else {
        await DatabaseHelper.instance.updateServiceRecord(result);
        showMessage('Riwayat servis berhasil diperbarui.');
      }

      await loadRecords();
    } catch (e) {
      showMessage('Gagal menyimpan servis: $e');
    }
  }

  Future<void> deleteRecord(ServiceRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Riwayat Servis?'),
        content: const Text(
          'Data riwayat servis yang dihapus tidak dapat dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await DatabaseHelper.instance.deleteServiceRecord(record.id);
      await loadRecords();
      showMessage('Riwayat servis berhasil dihapus.');
    } catch (e) {
      showMessage('Gagal menghapus servis: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = widget.vehicle;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),
      appBar: AppBar(
        title: const Text(
          'Riwayat Servis',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E40AF),
        elevation: 0,
      ),
      floatingActionButton: vehicle == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => openForm(),
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Servis'),
            ),
      body: vehicle == null
          ? _buildEmptyVehicle()
          : RefreshIndicator(
              onRefresh: loadRecords,
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : records.isEmpty
                      ? _buildEmptyHistory()
                      : _buildHistoryList(vehicle),
            ),
    );
  }

  Widget _buildEmptyVehicle() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.garage_outlined,
              size: 65,
              color: Color(0xFF93C5FD),
            ),
            SizedBox(height: 16),
            Text(
              'Belum Ada Kendaraan',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Tambahkan kendaraan melalui menu Garasi terlebih dahulu.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyHistory() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: const [
        SizedBox(height: 130),
        Icon(
          Icons.history,
          size: 75,
          color: Color(0xFF93C5FD),
        ),
        SizedBox(height: 16),
        Center(
          child: Text(
            'Belum Ada Riwayat Servis',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(height: 8),
        Center(
          child: Text(
            'Tekan tombol Tambah Servis untuk mencatat perawatan kendaraan.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ),
      ],
    );
  }

  Widget _buildHistoryList(Vehicle vehicle) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.two_wheeler,
                color: Colors.white,
                size: 38,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.fullName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${vehicle.plateNumber} • ${vehicle.currentKm} KM',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Catatan Perawatan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${records.length} Catatan',
              style: const TextStyle(
                color: Color(0xFF2563EB),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...records.map((record) => _buildRecordCard(record)),
      ],
    );
  }

  Widget _buildRecordCard(ServiceRecord record) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.build_circle_outlined,
                  color: Color(0xFF2563EB),
                  size: 25,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.serviceType,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatDate(record.date),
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
                    openForm(record: record);
                  } else if (value == 'delete') {
                    deleteRecord(record);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 19),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                          size: 19,
                        ),
                        SizedBox(width: 8),
                        Text('Hapus'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Kilometer',
                style: TextStyle(color: Colors.grey),
              ),
              Text(
                '${record.kilometer} KM',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Biaya Servis',
                style: TextStyle(color: Colors.grey),
              ),
              Text(
                formatCurrency(record.cost),
                style: const TextStyle(
                  color: Color(0xFF2563EB),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          if (record.notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                record.notes,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// =====================================
// FORM TAMBAH DAN EDIT SERVIS
// =====================================

class ServiceFormDialog extends StatefulWidget {
  final Vehicle vehicle;
  final ServiceRecord? record;

  const ServiceFormDialog({
    super.key,
    required this.vehicle,
    this.record,
  });

  @override
  State<ServiceFormDialog> createState() => _ServiceFormDialogState();
}

class _ServiceFormDialogState extends State<ServiceFormDialog> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController typeController;
  late TextEditingController kmController;
  late TextEditingController costController;
  late TextEditingController notesController;

  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();

    final record = widget.record;

    typeController = TextEditingController(
      text: record?.serviceType ?? '',
    );

    kmController = TextEditingController(
      text: record?.kilometer.toString() ??
          widget.vehicle.currentKm.toString(),
    );

    costController = TextEditingController(
      text: record?.cost.toString() ?? '',
    );

    notesController = TextEditingController(
      text: record?.notes ?? '',
    );

    selectedDate = record?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    typeController.dispose();
    kmController.dispose();
    costController.dispose();
    notesController.dispose();
    super.dispose();
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  Future<void> chooseDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  void saveRecord() {
    if (!formKey.currentState!.validate()) return;

    final record = ServiceRecord(
      id: widget.record?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      vehicleId: widget.vehicle.id,
      serviceType: typeController.text.trim(),
      date: selectedDate,
      kilometer: int.parse(kmController.text),
      cost: int.parse(costController.text),
      notes: notesController.text.trim(),
    );

    Navigator.pop(context, record);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.record != null;

    return AlertDialog(
      title: Text(
        isEditing ? 'Edit Riwayat Servis' : 'Tambah Servis',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: Color(0xFF1D4ED8),
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: typeController,
                decoration: const InputDecoration(
                  labelText: 'Jenis Servis',
                  hintText: 'Contoh: Ganti Oli Mesin',
                  prefixIcon: Icon(Icons.build_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Jenis servis wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: chooseDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal Servis',
                    prefixIcon: Icon(Icons.calendar_month),
                    border: OutlineInputBorder(),
                  ),
                  child: Text(formatDate(selectedDate)),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: kmController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Kilometer',
                  suffixText: 'KM',
                  prefixIcon: Icon(Icons.speed),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (int.tryParse(value ?? '') == null) {
                    return 'Masukkan kilometer yang valid';
                  }

                  if (int.parse(value!) < 0) {
                    return 'Kilometer tidak boleh negatif';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: costController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Biaya Servis',
                  prefixText: 'Rp ',
                  prefixIcon: Icon(Icons.payments_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (int.tryParse(value ?? '') == null) {
                    return 'Masukkan biaya yang valid';
                  }

                  if (int.parse(value!) < 0) {
                    return 'Biaya tidak boleh negatif';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan (Opsional)',
                  hintText: 'Tambahkan keterangan servis...',
                  prefixIcon: Icon(Icons.notes),
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: saveRecord,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF2563EB),
            foregroundColor: Colors.white,
          ),
          child: Text(isEditing ? 'Simpan Perubahan' : 'Simpan'),
        ),
      ],
    );
  }
}
