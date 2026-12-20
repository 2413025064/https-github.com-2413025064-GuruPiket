typedef HariPekan = Map<String, dynamic>;

class DateHelper {
  static const List<String> _namaHari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  static const List<String> _hariSingkat = [
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> _namaBulan = [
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

  static const List<String> _bulanSingkat = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String greeting([DateTime? dt]) {
    final hour = (dt ?? DateTime.now()).hour;
    if (hour >= 4 && hour < 11) return 'Selamat pagi';
    if (hour >= 11 && hour < 15) return 'Selamat siang';
    if (hour >= 15 && hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  static String hariIni([DateTime? dt]) {
    final d = dt ?? DateTime.now();
    return _namaHari[d.weekday - 1];
  }

  static String hariKerjaAktif([DateTime? dt]) {
    final d = dt ?? DateTime.now();
    if (d.weekday >= 1 && d.weekday <= 5) {
      return _namaHari[d.weekday - 1];
    }
    return 'Senin';
  }

  static String formatTanggalLengkap([DateTime? dt]) {
    final d = dt ?? DateTime.now();
    return '${_namaHari[d.weekday - 1]},${d.day} ${_namaBulan[d.month - 1]}${d.year}';
  }

  static String formatTanggal([DateTime? dt]) {
    final d = dt ?? DateTime.now();
    return '${d.day} ${_namaBulan[d.month - 1]}${d.year}';
  }

  static String formatTanggalSingkat([DateTime? dt]) {
    final d = dt ?? DateTime.now();
    return '${d.day} ${_bulanSingkat[d.month - 1]}${d.year}';
  }

  static String bulanTahun([DateTime? dt]) {
    final d = dt ?? DateTime.now();
    return '${_namaBulan[d.month - 1]}${d.year}';
  }

  static String tahunAkademik([DateTime? dt]) {
    final d = dt ?? DateTime.now();
    return d.month >= 7 ? '${d.year}/${d.year + 1}' : '${d.year - 1}/${d.year}';
  }

  static String semesterAktif([DateTime? dt]) {
    final d = dt ?? DateTime.now();
    return d.month >= 7 ? 'Semester Ganjil' : 'Semester Genap';
  }

  static List<HariPekan> pekanIni([DateTime? dt]) {
    final now = dt ?? DateTime.now();
    final monday = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));

    return List.generate(5, (i) {
      final date = monday.add(Duration(days: i));
      final isToday = date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
      return {
        'hari': _namaHari[i],
        'singkat': _hariSingkat[i],
        'tanggal': '${date.day}',
        'date': date,
        'isToday': isToday,
      };
    });
  }

  static String waktuRelatif(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Baru saja';
    if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
    if (diff.inHours < 24) return '${diff.inHours} jam lalu';
    if (diff.inDays == 1) return 'Kemarin';
    return formatTanggalSingkat(dt);
  }
}