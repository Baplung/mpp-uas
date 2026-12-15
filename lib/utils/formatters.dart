/// Format angka & tanggal sederhana tanpa dependency tambahan.
library;

const List<String> _bulan = [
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

const List<String> _hari = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

/// 275000 -> "Rp 275.000"
String formatRupiah(int value) {
  final isNegative = value < 0;
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    buffer.write(digits[i]);
    if (remaining > 1 && remaining % 3 == 1) {
      buffer.write('.');
    }
  }
  return '${isNegative ? '-' : ''}Rp $buffer';
}

/// 350000 -> "350 rb"
String formatRupiahRingkas(int value) {
  if (value >= 1000000) {
    final juta = value / 1000000;
    return '${juta.toStringAsFixed(juta >= 10 ? 0 : 1).replaceAll('.', ',')} jt';
  }
  if (value >= 1000) {
    final ribu = value / 1000;
    return '${ribu.toStringAsFixed(ribu >= 100 ? 0 : 1).replaceAll('.', ',')} rb';
  }
  return formatRupiah(value);
}

/// 14 Juli 2024
String formatTanggal(DateTime date) {
  return '${date.day} ${_bulan[date.month - 1]} ${date.year}';
}

/// Sabtu, 14 Juli 2024
String formatTanggalLengkap(DateTime date) {
  return '${_hari[date.weekday - 1]}, ${formatTanggal(date)}';
}

/// 14/07/2024
String formatTanggalPendek(DateTime date) {
  final d = date.day.toString().padLeft(2, '0');
  final m = date.month.toString().padLeft(2, '0');
  return '$d/$m/${date.year}';
}

/// 21.5 -> "+21,5%"
String formatPerubahanPersen(double percent) {
  final sign = percent >= 0 ? '+' : '';
  return '$sign${percent.toStringAsFixed(1).replaceAll('.', ',')}%';
}

/// 14 Juli 2024 • 2 orang
String formatKunjungan(DateTime date, int pax) {
  return '${formatTanggal(date)} • $pax orang';
}
