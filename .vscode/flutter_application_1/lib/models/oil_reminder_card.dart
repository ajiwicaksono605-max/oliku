
import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../models/service_record.dart';

class OilReminderCard extends StatelessWidget {
  final String? vehicleId;
  final int currentKm;

  const OilReminderCard({
    super.key,
    required this.vehicleId,
    required this.currentKm,
  });

  static const int kmInterval = 2000;
  static const int monthInterval = 3;

  @override
  Widget build(BuildContext context) {
    if (vehicleId == null) {
      return _buildMessage(
        icon: Icons.motorcycle_outlined,
        title: 'Kendaraan belum tersedia',
        message: 'Tambahkan kendaraan melalui menu Garasi.',
        color: const Color(0xFF64748B),
      );
    }

    return FutureBuilder<ServiceRecord?>(
      future: DatabaseHelper.instance.getLatestOilChange(
        vehicleId!,
      ),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return _buildMessage(
            icon: Icons.error_outline,
            title: 'Pengingat tidak tersedia',
            message: 'Gagal membaca riwayat ganti oli.',
            color: const Color(0xFFDC2626),
          );
        }

        final record = snapshot.data;

        if (record == null) {
          return _buildMessage(
            icon: Icons.oil_barrel_outlined,
            title: 'Belum ada catatan ganti oli',
            message:
                'Tambahkan riwayat ganti oli pertama untuk mengaktifkan pengingat.',
            color: const Color(0xFF2563EB),
          );
        }

        return _buildReminder(record);
      },
    );
  }

  Widget _buildReminder(ServiceRecord record) {
    final nextKm = record.kilometer + kmInterval;
    final remainingKm = nextKm - currentKm;

    final nextDate = DateTime(
      record.date.year,
      record.date.month + monthInterval,
      record.date.day,
    );

    final now = DateTime.now();
    final isKmDue = remainingKm <= 0;
    final isDateDue = !now.isBefore(nextDate);
    final isDue = isKmDue || isDateDue;

    final daysRemaining = nextDate.difference(now).inDays;

    final color = isDue
        ? const Color(0xFFDC2626)
        : const Color(0xFF2563EB);

    final title = isDue
        ? 'Waktunya Ganti Oli!'
        : 'Oli Masih dalam Kondisi Interval';

    final message = isDue
        ? 'Segera lakukan penggantian oli kendaraan.'
        : 'Penggantian oli berikutnya belum jatuh tempo.';

    return Card(
      elevation: 0,
      color: color.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: color.withValues(alpha: 0.25),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.oil_barrel_outlined,
                  color: color,
                  size: 28,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'SMART REMINDER',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                Icon(
                  isDue
                      ? Icons.warning_amber_rounded
                      : Icons.check_circle_outline,
                  color: color,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 5),
            Text(message),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            _infoRow(
              'KM terakhir ganti oli',
              '${record.kilometer} KM',
            ),
            const SizedBox(height: 10),
            _infoRow(
              'Target kilometer',
              '$nextKm KM',
            ),
            const SizedBox(height: 10),
            _infoRow(
              'Target tanggal',
              _formatDate(nextDate),
            ),
            const SizedBox(height: 14),
            if (isDue)
              Text(
                isKmDue && isDateDue
                    ? 'Pengingat berdasarkan KM dan tanggal.'
                    : isKmDue
                        ? 'Interval kilometer telah tercapai.'
                        : 'Interval waktu telah tercapai.',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              )
            else
              Text(
                'Sisa $remainingKm KM atau $daysRemaining hari.',
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String title,
    required String message,
    required Color color,
  }) {
    return Card(
      elevation: 0,
      color: color.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(message),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
