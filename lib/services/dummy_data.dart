import '../models/app_models.dart';
import '../utils/date_helper.dart';

class DummyData {
  static List<Guru> get daftarGuru => const [
        Guru(
          id: 'g1',
          nama: 'Ahmad Fauzi, S.Si',
          nip: '19850214 200903 1 008',
          email: 'ahmadfauzi@gmail.com',
          noHp: '0813-6622-9012',
          mataPelajaran: 'Fisika',
          tersedia: true,
          aktif: true,
        ),
        Guru(
          id: 'g2',
          nama: 'Dra. Siti Aminah, M.Pd',
          nip: '19790812 200501 2 004',
          email: 'sitiaminah@sekolah.sch.id',
          noHp: '0812-3456-7890',
          mataPelajaran: 'Matematika',
          tersedia: true,
          aktif: true,
        ),
        Guru(
          id: 'g3',
          nama: 'Budi Santoso, S.Pd',
          nip: '19830521 200801 1 011',
          email: 'budisantoso@sekolah.sch.id',
          noHp: '0812-9876-5432',
          mataPelajaran: 'Bahasa Inggris',
          tersedia: false,
          aktif: true,
        ),
        Guru(
          id: 'g4',
          nama: 'Rina Wijaya, M.Pd',
          nip: '19871103 201101 2 007',
          email: 'rinawijaya@sekolah.sch.id',
          noHp: '0813-4567-8901',
          mataPelajaran: 'Kimia',
          tersedia: true,
          aktif: true,
        ),
        Guru(
          id: 'g5',
          nama: 'Hendra Gunawan, S.Kom',
          nip: '19900419 201503 1 003',
          email: 'hendragunawan@sekolah.sch.id',
          noHp: '0852-1122-3344',
          mataPelajaran: 'Informatika',
          tersedia: true,
          aktif: true,
        ),
        Guru(
          id: 'g6',
          nama: 'Dewi Lestari, S.Pd',
          nip: '19880925 201402 2 009',
          email: 'dewilestari@sekolah.sch.id',
          noHp: '0815-7788-9900',
          mataPelajaran: 'Biologi',
          tersedia: true,
          aktif: true,
        ),
        Guru(
          id: 'g7',
          nama: 'Agus Setiawan, S.Pd',
          nip: '19810310 200604 1 015',
          email: 'agussetiawan@sekolah.sch.id',
          noHp: '0812-5544-3322',
          mataPelajaran: 'Bahasa Indonesia',
          tersedia: false,
          aktif: true,
        ),
        Guru(
          id: 'g8',
          nama: 'Nadia Putri, M.Si',
          nip: '19920715 201801 2 012',
          email: 'nadiaputri@sekolah.sch.id',
          noHp: '0821-8899-0011',
          mataPelajaran: 'Ekonomi',
          tersedia: true,
          aktif: true,
        ),
      ];

  static List<Jadwal> get daftarJadwal {
    final hariAktif = DateHelper.hariKerjaAktif();
    return [
      Jadwal(
        id: 'j1',
        guruId: 'g1',
        guruNama: 'Ahmad Fauzi, S.Si',
        mataPelajaran: 'Fisika',
        kelas: 'XI IPA 1',
        hari: hariAktif,
        jamMulai: '07:30',
        jamSelesai: '09:00',
      ),
      Jadwal(
        id: 'j2',
        guruId: 'g2',
        guruNama: 'Dra. Siti Aminah, M.Pd',
        mataPelajaran: 'Matematika',
        kelas: 'XII IPA 2',
        hari: hariAktif,
        jamMulai: '09:15',
        jamSelesai: '10:45',
      ),
      Jadwal(
        id: 'j3',
        guruId: 'g3',
        guruNama: 'Budi Santoso, S.Pd',
        mataPelajaran: 'Bahasa Inggris',
        kelas: 'X-3',
        hari: hariAktif,
        jamMulai: '11:00',
        jamSelesai: '12:30',
      ),
      Jadwal(
        id: 'j4',
        guruId: 'g5',
        guruNama: 'Hendra Gunawan, S.Kom',
        mataPelajaran: 'Informatika',
        kelas: 'XI IPA 2',
        hari: hariAktif,
        jamMulai: '13:00',
        jamSelesai: '14:30',
      ),
      const Jadwal(
        id: 'j5',
        guruId: 'g4',
        guruNama: 'Rina Wijaya, M.Pd',
        mataPelajaran: 'Kimia',
        kelas: 'XI IPA 1',
        hari: 'Senin',
        jamMulai: '09:15',
        jamSelesai: '10:45',
      ),
      const Jadwal(
        id: 'j6',
        guruId: 'g6',
        guruNama: 'Dewi Lestari, S.Pd',
        mataPelajaran: 'Biologi',
        kelas: 'X-1',
        hari: 'Selasa',
        jamMulai: '07:30',
        jamSelesai: '09:00',
      ),
      const Jadwal(
        id: 'j7',
        guruId: 'g1',
        guruNama: 'Ahmad Fauzi, S.Si',
        mataPelajaran: 'Fisika',
        kelas: 'XII IPA 1',
        hari: 'Rabu',
        jamMulai: '10:45',
        jamSelesai: '12:15',
      ),
      const Jadwal(
        id: 'j8',
        guruId: 'g7',
        guruNama: 'Agus Setiawan, S.Pd',
        mataPelajaran: 'Bahasa Indonesia',
        kelas: 'X-2',
        hari: 'Kamis',
        jamMulai: '08:15',
        jamSelesai: '09:45',
      ),
      const Jadwal(
        id: 'j9',
        guruId: 'g8',
        guruNama: 'Nadia Putri, M.Si',
        mataPelajaran: 'Ekonomi',
        kelas: 'XI IPS 1',
        hari: 'Jumat',
        jamMulai: '07:30',
        jamSelesai: '09:00',
      ),
      const Jadwal(
        id: 'j10',
        guruId: 'g2',
        guruNama: 'Dra. Siti Aminah, M.Pd',
        mataPelajaran: 'Matematika',
        kelas: 'X-4',
        hari: 'Jumat',
        jamMulai: '09:15',
        jamSelesai: '10:45',
      ),
    ];
  }

  static List<Penugasan> get daftarPenugasan {
    final today = DateTime.now();
    final tomorrow = today.add(const Duration(days: 1));
    final yesterday = today.subtract(const Duration(days: 1));

    return [
      Penugasan(
        id: 'TGS-${today.year}-884',
        guruPenggantiId: 'g1',
        guruPenggantiNama: 'Ahmad Fauzi, S.Si',
        guruAsliId: 'g3',
        guruAsliNama: 'Budi Santoso, S.Pd',
        mataPelajaran: 'Bahasa Inggris',
        kelas: 'X-3',
        tanggal: DateHelper.formatTanggal(today),
        jam: '11:00 - 12:30',
        status: 'menunggu',
      ),
      Penugasan(
        id: 'TGS-${today.year}-885',
        guruPenggantiId: 'g2',
        guruPenggantiNama: 'Dra. Siti Aminah, M.Pd',
        guruAsliId: 'g7',
        guruAsliNama: 'Agus Setiawan, S.Pd',
        mataPelajaran: 'Bahasa Indonesia',
        kelas: 'X-2',
        tanggal: DateHelper.formatTanggal(tomorrow),
        jam: '08:15 - 09:45',
        status: 'diterima',
      ),
      Penugasan(
        id: 'TGS-${today.year}-880',
        guruPenggantiId: 'g4',
        guruPenggantiNama: 'Rina Wijaya, M.Pd',
        guruAsliId: 'g6',
        guruAsliNama: 'Dewi Lestari, S.Pd',
        mataPelajaran: 'Biologi',
        kelas: 'X-1',
        tanggal: DateHelper.formatTanggal(yesterday),
        jam: '07:30 - 09:00',
        status: 'diterima',
      ),
    ];
  }

  static List<AppNotification> get daftarNotifikasi {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'n1',
        userId: 'g1',
        title: 'Penugasan Piket Baru',
        message:
            'Anda ditugaskan menggantikan Budi Santoso, S.Pd di kelas X-3 (Bahasa Inggris) pukul 11:00 - 12:30.',
        type: 'penugasan',
        isRead: false,
        createdAt: now.subtract(const Duration(minutes: 12)),
      ),
      AppNotification(
        id: 'n2',
        userId: 'admin',
        title: 'Konfirmasi Penugasan Diterima',
        message:
            'Dra. Siti Aminah, M.Pd telah menyetujui jadwal pengganti kelas X-2 untuk ${DateHelper.formatTanggalSingkat(now.add(const Duration(days: 1)))}.',
        type: 'perubahan_jadwal',
        isRead: false,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: 'n3',
        userId: 'all',
        title: 'Sinkronisasi Jadwal Selesai',
        message:
            'Jadwal pekan ${DateHelper.bulanTahun(now)} (${DateHelper.tahunAkademik(now)}) telah diperbarui.',
        type: 'sistem',
        isRead: true,
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
      ),
    ];
  }
}
