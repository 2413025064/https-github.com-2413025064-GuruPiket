import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/app_models.dart';
import '../services/app_store.dart';

class AdminTeachersScreen extends StatefulWidget {
  const AdminTeachersScreen({super.key});

  @override
  State<AdminTeachersScreen> createState() => _AdminTeachersScreenState();
}

class _AdminTeachersScreenState extends State<AdminTeachersScreen> {
  static const Color _primaryBlue = Color(0xFF1D5BF0);
  static const Color _deepBlue = Color(0xFF0A47B5);
  static const Color _background = Color(0xFFF6F8FC);
  static const Color _softBlue = Color(0xFFEDF2FF);
  static const Color _cardBorder = Color(0xFFE9EEF8);
  static const Color _navy = Color(0xFF111B33);
  static const Color _muted = Color(0xFF64748B);
  static const Color _success = Color(0xFF15803D);
  static const Color _danger = Color(0xFFDC2626);
  static const Color _dangerSoft = Color(0xFFFEE2E2);

  String _searchQuery = '';
  String _selectedMapel = 'Semua Mapel';

  static const _mapelFilters = [
    'Semua Mapel',
    'Matematika',
    'Fisika',
    'B. Inggris',
    'B. Indonesia',
    'Informatika',
  ];

  bool _matchesMapel(Guru g) {
    if (_selectedMapel == 'Semua Mapel') return true;
    final m = g.mataPelajaran.toLowerCase();
    if (_selectedMapel == 'B. Inggris') return m.contains('inggris');
    if (_selectedMapel == 'B. Indonesia') return m.contains('indonesia');
    return m.contains(_selectedMapel.toLowerCase());
  }

  void _confirmDelete(Guru guru) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Data Guru?'),
        content: Text('Data ${guru.nama} akan dihapus dari daftar guru.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AppStore>().deleteTeacher(guru.id);
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${guru.nama} berhasil dihapus.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: _danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final filtered = store.teachers.where((g) {
      final q = _searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          g.nama.toLowerCase().contains(q) ||
          g.nip.toLowerCase().contains(q) ||
          g.mataPelajaran.toLowerCase().contains(q);
      return matchSearch && _matchesMapel(g);
    }).toList();

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: _navy,
        elevation: 0,
        title: const Text(
          'Data Guru Sekolah',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _softBlue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${store.totalGuruAktif} Aktif',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: _primaryBlue,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Cari nama guru atau NIP...',
              filled: true,
              fillColor: Colors.white,
              prefixIcon: const Icon(Icons.search_rounded, color: _muted),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _cardBorder),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: _cardBorder),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AddEditTeacherScreen(),
                ),
              ),
              icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
              label: const Text('Tambah Guru'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _mapelFilters.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final item = _mapelFilters[index];
                final selected = item == _selectedMapel;
                return InkWell(
                  onTap: () => setState(() => _selectedMapel = item),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? _deepBlue : _softBlue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      item,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : _navy,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _cardBorder),
              ),
              child: const Center(
                child: Text(
                  'Tidak ada guru yang cocok dengan pencarian.',
                  style: TextStyle(color: _muted),
                ),
              ),
            )
          else
            ...filtered.map((guru) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _cardBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 23,
                          backgroundColor: _primaryBlue,
                          child: Text(
                            guru.nama.isNotEmpty
                                ? guru.nama[0].toUpperCase()
                                : 'G',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 17,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                guru.nama,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: _navy,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'NIP. ${guru.nip}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: _muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: guru.tersedia ? _success : _dangerSoft,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            guru.tersedia ? 'Tersedia' : 'Berhalangan',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: guru.tersedia ? Colors.white : _danger,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F6FC),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.menu_book_rounded,
                            size: 17,
                            color: _primaryBlue,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              guru.mataPelajaran,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: _navy,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(
                          guru.tersedia
                              ? Icons.check_circle_outline_rounded
                              : Icons.event_busy_rounded,
                          size: 16,
                          color: guru.tersedia ? _success : _danger,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            guru.tersedia
                                ? 'Siap ditugaskan piket'
                                : 'Sedang mengajar / izin',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _navy,
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  AddEditTeacherScreen(existingGuru: guru),
                            ),
                          ),
                          icon: const Icon(Icons.edit_outlined, size: 15),
                          label: const Text('Edit'),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: _softBlue,
                            foregroundColor: _navy,
                            side: BorderSide.none,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        InkWell(
                          onTap: () => _confirmDelete(guru),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: _dangerSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              color: _danger,
                              size: 19,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

class AddEditTeacherScreen extends StatefulWidget {
  final Guru? existingGuru;

  const AddEditTeacherScreen({super.key, this.existingGuru});

  @override
  State<AddEditTeacherScreen> createState() => _AddEditTeacherScreenState();
}

class _AddEditTeacherScreenState extends State<AddEditTeacherScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _nipController;
  late final TextEditingController _emailController;
  late final TextEditingController _hpController;
  late String _selectedMapel;
  late bool _tersedia;

  static const _mapelOptions = [
    'Matematika Wajib (Kelas X, XI)',
    'Matematika Peminatan (Kelas XII)',
    'Fisika (Kelas XI, XII)',
    'Bahasa Inggris (Kelas X)',
    'Bahasa Indonesia (Kelas X, XI)',
    'Informatika & Pemrograman',
  ];

  @override
  void initState() {
    super.initState();
    final g = widget.existingGuru;
    _namaController = TextEditingController(text: g?.nama ?? '');
    _nipController = TextEditingController(text: g?.nip ?? '');
    _emailController = TextEditingController(text: g?.email ?? '');
    _hpController = TextEditingController(text: g?.noHp ?? '');
    _selectedMapel = g != null && _mapelOptions.contains(g.mataPelajaran)
        ? g.mataPelajaran
        : _mapelOptions.first;
    _tersedia = g?.tersedia ?? true;
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nipController.dispose();
    _emailController.dispose();
    _hpController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final store = context.read<AppStore>();
    final guru = Guru(
      id: widget.existingGuru?.id ??
          'g-${DateTime.now().millisecondsSinceEpoch}',
      nama: _namaController.text.trim(),
      nip: _nipController.text.trim(),
      email: _emailController.text.trim(),
      noHp: _hpController.text.trim(),
      mataPelajaran: _selectedMapel,
      tersedia: _tersedia,
      aktif: true,
    );

    if (widget.existingGuru != null) {
      store.updateTeacher(guru);
    } else {
      store.addTeacher(guru);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.existingGuru != null
              ? 'Data guru berhasil diperbarui.'
              : 'Guru baru berhasil ditambahkan.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingGuru != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF111B33),
        elevation: 0,
        title: Text(
          isEdit ? 'Edit Data Guru' : 'Tambah Guru Baru',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE9EEF8)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nama Lengkap & Gelar *',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _namaController,
                    decoration: const InputDecoration(
                      hintText: 'cth. Dra. Sri Wahyuni, M.Pd',
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Nama wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'NIP / NUPTK *',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nipController,
                    decoration: const InputDecoration(
                      hintText: '18 digit angka NIP',
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'NIP wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Email Resmi Sekolah *',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      hintText: 'nama@sman1teladan.sch.id',
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Email wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Nomor WhatsApp/Telepon *',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _hpController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      hintText: '0812-XXXX-XXXX',
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Nomor telepon wajib diisi'
                        : null,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Mata Pelajaran Diampu *',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: _selectedMapel,
                    items: _mapelOptions
                        .map(
                          (m) => DropdownMenuItem(
                            value: m,
                            child: Text(m, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _selectedMapel = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Tersedia untuk Pengganti (Piket)',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                    value: _tersedia,
                    onChanged: (v) => setState(() => _tersedia = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Batal'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _save,
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const Text('Simpan Data'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0A47B5),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
