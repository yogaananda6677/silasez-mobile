/// Helper untuk label tanggal ala aplikasi chat: "Hari ini", "Kemarin",
/// atau tanggal biasa (`dd MMMM yyyy`) untuk selain itu.
class DateLabelHelper {
  DateLabelHelper._();

  static const _bulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  /// Dibandingkan berdasarkan tanggal lokal (bukan jam), jadi pesan yang
  /// dikirim jam 00:01 dan 23:59 di hari yang sama tetap dianggap satu
  /// hari, dan pesan lewat tengah malam akan pindah label.
  static bool isSameDay(DateTime a, DateTime b) {
    final la = a.toLocal();
    final lb = b.toLocal();
    return la.year == lb.year && la.month == lb.month && la.day == lb.day;
  }

  static String label(DateTime dateTime) {
    final now = DateTime.now();
    final date = dateTime.toLocal();

    if (isSameDay(date, now)) return 'Hari ini';

    final yesterday = now.subtract(const Duration(days: 1));
    if (isSameDay(date, yesterday)) return 'Kemarin';

    return '${date.day} ${_bulan[date.month - 1]} ${date.year}';
  }
}
