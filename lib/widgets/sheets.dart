import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../logic/format.dart';
import '../logic/utang_piutang.dart';
import '../models/catatan.dart';
import '../models/kontak.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'common.dart';

Future<T?> tampilkanLembar<T>(BuildContext context, Widget isi) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => isi,
  );
}

void tampilkanPesan(BuildContext context, String teks) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(teks)));
}

/// Dialog konfirmasi sebelum menghapus. Hasilnya true jika pengguna setuju.
Future<bool> konfirmasiHapus(
  BuildContext context, {
  required String judul,
  required String pesan,
}) async {
  final setuju = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(judul),
      content: Text(pesan),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Hapus', style: TextStyle(color: AppColors.red)),
        ),
      ],
    ),
  );
  return setuju ?? false;
}

class Lembar extends StatelessWidget {
  const Lembar({
    super.key,
    required this.judul,
    required this.anak,
    this.subjudul,
  });

  final String judul;
  final String? subjudul;
  final Widget anak;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.line,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(judul, style: appText(18, weight: 700)),
                  if (subjudul != null) ...[
                    const SizedBox(height: 5),
                    Text(
                      subjudul!,
                      style: appText(11, color: AppColors.muted, height: 1.5),
                    ),
                  ],
                  const SizedBox(height: 20),
                  anak,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration gayaInput(String hint, {String? prefix}) {
  OutlineInputBorder garis(Color warna, double tebal) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: warna, width: tebal),
    );
  }

  return InputDecoration(
    hintText: hint,
    hintStyle: appText(12, color: AppColors.muted),
    prefixIcon: prefix == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(left: 14, right: 10),
            child: Text(prefix, style: appText(15, weight: 600)),
          ),
    prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
    filled: true,
    fillColor: AppColors.soft,
    contentPadding: EdgeInsets.symmetric(
      horizontal: prefix == null ? 14 : 0,
      vertical: 15,
    ),
    border: garis(Colors.transparent, 0),
    enabledBorder: garis(Colors.transparent, 0),
    focusedBorder: garis(AppColors.ink, 1.2),
    errorBorder: garis(AppColors.red, 1),
    focusedErrorBorder: garis(AppColors.red, 1.2),
  );
}

class _SegmenTipe extends StatelessWidget {
  const _SegmenTipe({required this.nilai, required this.onChanged});

  final TipeCatatan nilai;
  final ValueChanged<TipeCatatan> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          for (final tipe in TipeCatatan.values)
            Expanded(
              child: InkWell(
                onTap: () => onChanged(tipe),
                borderRadius: BorderRadius.circular(11),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: nilai == tipe ? AppColors.ink : Colors.transparent,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    tipe.label,
                    style: appText(
                      12,
                      weight: 600,
                      color: nilai == tipe
                          ? AppColors.surface
                          : AppColors.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PilihTanggal extends StatelessWidget {
  const _PilihTanggal({
    required this.label,
    required this.nilai,
    required this.onTap,
    this.onHapus,
  });

  final String label;
  final DateTime? nilai;
  final VoidCallback onTap;
  final VoidCallback? onHapus;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.soft,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              size: 14,
              color: AppColors.muted,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: appText(9, color: AppColors.muted)),
                  const SizedBox(height: 2),
                  Text(
                    nilai == null ? 'Tidak diatur' : formatTanggal(nilai!),
                    style: appText(11.5, weight: 600),
                  ),
                ],
              ),
            ),
            if (nilai != null && onHapus != null)
              InkWell(
                onTap: onHapus,
                child: const Icon(
                  Icons.close_rounded,
                  size: 15,
                  color: AppColors.muted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class FormCatatanSheet extends StatefulWidget {
  const FormCatatanSheet({super.key, this.kontakAwal, this.catatanAwal});

  final int? kontakAwal;

  /// Diisi saat mengubah catatan yang sudah ada (mode ubah).
  final Catatan? catatanAwal;

  @override
  State<FormCatatanSheet> createState() => _FormCatatanSheetState();
}

class _FormCatatanSheetState extends State<FormCatatanSheet> {
  late TipeCatatan _tipe;
  late DateTime _tanggal;
  DateTime? _jatuhTempo;
  int? _kontakId;
  String? _error;

  final _nominal = TextEditingController();
  final _keterangan = TextEditingController();

  bool get _modeUbah => widget.catatanAwal != null;

  @override
  void initState() {
    super.initState();
    _tipe = TipeCatatan.piutang;
    _tanggal = context.read<AppState>().hariIni;

    final awal = widget.catatanAwal;
    if (awal != null) {
      _tipe = awal.tipe;
      _tanggal = awal.tanggal;
      _jatuhTempo = awal.jatuhTempo;
      _kontakId = awal.kontakId;
      _nominal.text = '${awal.jumlah}';
      _keterangan.text = awal.keterangan;
      return;
    }

    final kontak = context.read<AppState>().semuaKontak;
    if (widget.kontakAwal != null &&
        kontak.any((item) => item.id == widget.kontakAwal)) {
      _kontakId = widget.kontakAwal;
    } else {
      _kontakId = kontak.isEmpty ? null : kontak.first.id;
    }
  }

  @override
  void dispose() {
    _nominal.dispose();
    _keterangan.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal({required bool jatuhTempo}) async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: jatuhTempo ? (_jatuhTempo ?? _tanggal) : _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      locale: const Locale('id', 'ID'),
    );
    if (hasil == null) return;

    setState(() {
      if (jatuhTempo) {
        _jatuhTempo = hasil;
      } else {
        _tanggal = hasil;
      }
      _error = null;
    });
  }

  void _simpan() {
    final state = context.read<AppState>();
    final nominal = parseRupiah(_nominal.text);

    if (_kontakId == null) {
      setState(() => _error = 'Pilih kontak dulu.');
      return;
    }
    if (nominal == null) {
      setState(() => _error = 'Nominal harus lebih dari 0.');
      return;
    }
    if (_jatuhTempo != null && _jatuhTempo!.isBefore(_tanggal)) {
      setState(
        () => _error = 'Jatuh tempo tidak boleh sebelum tanggal catatan.',
      );
      return;
    }

    final awal = widget.catatanAwal;
    if (awal != null) {
      final pesan = state.ubahCatatan(
        catatanId: awal.id,
        jumlah: nominal,
        tanggal: _tanggal,
        jatuhTempo: _jatuhTempo,
        keterangan: _keterangan.text,
      );
      if (pesan != null) {
        setState(() => _error = pesan);
        return;
      }
    } else {
      state.tambahCatatan(
        kontakId: _kontakId!,
        tipe: _tipe,
        jumlah: nominal,
        tanggal: _tanggal,
        jatuhTempo: _jatuhTempo,
        keterangan: _keterangan.text,
      );
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          _modeUbah ? 'Perubahan tersimpan.' : '${_tipe.label} baru tersimpan.',
        ),
      ),
    );
  }

  Future<void> _hapus() async {
    final awal = widget.catatanAwal!;
    final setuju = await konfirmasiHapus(
      context,
      judul: 'Hapus catatan?',
      pesan: 'Catatan ini dan riwayat pembayarannya akan dihapus.',
    );
    if (!setuju || !mounted) return;

    context.read<AppState>().hapusCatatan(awal.id);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: Text('Catatan dihapus.')));
  }

  @override
  Widget build(BuildContext context) {
    final kontak = context.watch<AppState>().semuaKontak;

    return Lembar(
      judul: _modeUbah ? 'Ubah catatan' : 'Catat transaksi',
      subjudul: _modeUbah
          ? 'Tipe dan kontak tidak bisa diubah. Hapus lalu catat ulang jika salah.'
          : 'Piutang berarti orang berutang ke kamu. Utang berarti kamu yang berutang.',
      anak: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SegmenTipe(
            nilai: _tipe,
            onChanged: (nilai) {
              if (_modeUbah) return;
              setState(() {
                _tipe = nilai;
                _error = null;
              });
            },
          ),
          const SizedBox(height: 14),
          if (kontak.isEmpty)
            Text(
              'Belum ada kontak. Tambahkan kontak dari tab Kontak.',
              style: appText(11, color: AppColors.red),
            )
          else
            DropdownButtonFormField<int>(
              initialValue: _kontakId,
              isExpanded: true,
              decoration: gayaInput('Pilih kontak'),
              icon: const Icon(Icons.expand_more_rounded, size: 18),
              items: [
                for (final item in kontak)
                  DropdownMenuItem(
                    value: item.id,
                    child: Text(item.nama, style: appText(12, weight: 500)),
                  ),
              ],
              onChanged: _modeUbah
                  ? null
                  : (nilai) => setState(() => _kontakId = nilai),
            ),
          const SizedBox(height: 12),
          TextField(
            controller: _nominal,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: appText(16, weight: 600),
            decoration: gayaInput('0', prefix: 'Rp'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _PilihTanggal(
                  label: 'Tanggal',
                  nilai: _tanggal,
                  onTap: () => _pilihTanggal(jatuhTempo: false),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _PilihTanggal(
                  label: 'Jatuh tempo',
                  nilai: _jatuhTempo,
                  onTap: () => _pilihTanggal(jatuhTempo: true),
                  onHapus: () => setState(() => _jatuhTempo = null),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _keterangan,
            maxLines: 2,
            maxLength: 80,
            style: appText(12),
            decoration: gayaInput('Keterangan, misal: pinjam biaya servis'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 4),
            Text(_error!, style: appText(10.5, color: AppColors.red)),
          ],
          const SizedBox(height: 16),
          PillButton(
            label: _modeUbah ? 'Simpan perubahan' : 'Simpan catatan',
            icon: Icons.check_rounded,
            onTap: _simpan,
          ),
          if (_modeUbah) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _hapus,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.red,
              ),
              label: Text(
                'Hapus catatan',
                style: appText(12, weight: 600, color: AppColors.red),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class FormPembayaranSheet extends StatefulWidget {
  const FormPembayaranSheet({super.key, required this.tipe, this.kontakAwal});

  final TipeCatatan tipe;
  final int? kontakAwal;

  @override
  State<FormPembayaranSheet> createState() => _FormPembayaranSheetState();
}

class _FormPembayaranSheetState extends State<FormPembayaranSheet> {
  int? _kontakId;
  String? _error;
  final _nominal = TextEditingController();

  @override
  void initState() {
    super.initState();
    final state = context.read<AppState>();
    final kandidat = _kandidatKontak(state);

    if (widget.kontakAwal != null &&
        kandidat.any((item) => item.id == widget.kontakAwal)) {
      _kontakId = widget.kontakAwal;
    } else if (kandidat.isNotEmpty) {
      _kontakId = kandidat.first.id;
    }
  }

  @override
  void dispose() {
    _nominal.dispose();
    super.dispose();
  }

  List<Kontak> _kandidatKontak(AppState state) {
    return state.semuaKontak.where((kontak) {
      // Kalau dibuka dari halaman detail, cukup kontak itu saja.
      // Jadi kontak yang sudah lunas tidak diam-diam diganti ke kontak lain.
      if (widget.kontakAwal != null && kontak.id != widget.kontakAwal) {
        return false;
      }
      return state
          .catatanKontak(kontak.id)
          .any((item) => item.tipe == widget.tipe && item.sisa > 0);
    }).toList();
  }

  int _sisa(AppState state) {
    if (_kontakId == null) return 0;
    return totalSisa(state.catatanKontak(_kontakId!), widget.tipe);
  }

  void _simpan() {
    final state = context.read<AppState>();
    final nominal = parseRupiah(_nominal.text);

    if (_kontakId == null) {
      setState(() => _error = 'Pilih kontak dulu.');
      return;
    }
    if (nominal == null) {
      setState(() => _error = 'Nominal harus lebih dari 0.');
      return;
    }

    final pesan = state.catatPembayaran(
      kontakId: _kontakId!,
      jumlah: nominal,
      tipe: widget.tipe,
      keterangan: widget.tipe == TipeCatatan.piutang
          ? 'Pembayaran diterima'
          : 'Pembayaran utang',
    );

    if (pesan != null) {
      setState(() => _error = pesan);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(content: Text('Pembayaran ${formatRupiah(nominal)} tersimpan.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final kontak = _kandidatKontak(state);
    final sisa = _sisa(state);
    final menerima = widget.tipe == TipeCatatan.piutang;

    return Lembar(
      judul: menerima ? 'Terima pembayaran' : 'Bayar utang',
      subjudul: menerima
          ? 'Pembayaran otomatis dipakai untuk piutang paling lama lebih dulu.'
          : 'Pembayaran otomatis dipakai untuk utang paling lama lebih dulu.',
      anak: kontak.isEmpty
          ? StateKosong(
              judul: widget.kontakAwal != null
                  ? (menerima ? 'Piutang sudah lunas' : 'Utang sudah lunas')
                  : (menerima ? 'Belum ada piutang' : 'Belum ada utang'),
              pesan: menerima
                  ? 'Catat piutang dulu sebelum menerima pembayaran.'
                  : 'Catat utang dulu sebelum melakukan pembayaran.',
              icon: Icons.receipt_long_outlined,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<int>(
                  initialValue: _kontakId,
                  isExpanded: true,
                  decoration: gayaInput('Pilih kontak'),
                  icon: const Icon(Icons.expand_more_rounded, size: 18),
                  items: [
                    for (final item in kontak)
                      DropdownMenuItem(
                        value: item.id,
                        child: Text(item.nama, style: appText(12, weight: 500)),
                      ),
                  ],
                  onChanged: (nilai) => setState(() {
                    _kontakId = nilai;
                    _error = null;
                  }),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.soft,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Text(
                        menerima ? 'Sisa piutang' : 'Sisa utang',
                        style: appText(11, color: AppColors.muted),
                      ),
                      const Spacer(),
                      Text(formatRupiah(sisa), style: appText(13, weight: 700)),
                      const SizedBox(width: 10),
                      InkWell(
                        onTap: () {
                          _nominal.text = '$sisa';
                          _nominal.selection = TextSelection.collapsed(
                            offset: _nominal.text.length,
                          );
                          setState(() => _error = null);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.lime,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text('Lunasi', style: appText(9, weight: 700)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _nominal,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: appText(16, weight: 600),
                  decoration: gayaInput('0', prefix: 'Rp'),
                  onChanged: (_) {
                    if (_error != null) setState(() => _error = null);
                  },
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: appText(10.5, color: AppColors.red)),
                ],
                const SizedBox(height: 16),
                PillButton(
                  label: menerima
                      ? 'Simpan pembayaran'
                      : 'Simpan pembayaran utang',
                  icon: Icons.check_rounded,
                  onTap: _simpan,
                ),
              ],
            ),
    );
  }
}

class TambahKontakSheet extends StatefulWidget {
  const TambahKontakSheet({super.key, this.kontak});

  /// Diisi saat mengubah kontak yang sudah ada (mode ubah).
  final Kontak? kontak;

  @override
  State<TambahKontakSheet> createState() => _TambahKontakSheetState();
}

class _TambahKontakSheetState extends State<TambahKontakSheet> {
  final _nama = TextEditingController();
  final _telepon = TextEditingController();
  String? _error;

  bool get _modeUbah => widget.kontak != null;

  @override
  void initState() {
    super.initState();
    final kontak = widget.kontak;
    if (kontak != null) {
      _nama.text = kontak.nama;
      _telepon.text = kontak.telepon;
    }
  }

  @override
  void dispose() {
    _nama.dispose();
    _telepon.dispose();
    super.dispose();
  }

  void _simpan() {
    if (_nama.text.trim().isEmpty) {
      setState(() => _error = 'Nama kontak wajib diisi.');
      return;
    }

    final state = context.read<AppState>();
    final kontak = widget.kontak;
    if (kontak != null) {
      state.ubahKontak(
        kontakId: kontak.id,
        nama: _nama.text,
        telepon: _telepon.text,
      );
    } else {
      state.tambahKontak(nama: _nama.text, telepon: _telepon.text);
    }

    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          _modeUbah ? 'Kontak diperbarui.' : 'Kontak baru tersimpan.',
        ),
      ),
    );
  }

  /// Sheet ditutup dengan nilai true supaya halaman detail ikut ditutup.
  Future<void> _hapus() async {
    final kontak = widget.kontak!;
    final setuju = await konfirmasiHapus(
      context,
      judul: 'Hapus kontak?',
      pesan: 'Kontak ${kontak.nama} dan semua catatannya akan dihapus.',
    );
    if (!setuju || !mounted) return;

    context.read<AppState>().hapusKontak(kontak.id);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context, true);
    messenger.showSnackBar(const SnackBar(content: Text('Kontak dihapus.')));
  }

  @override
  Widget build(BuildContext context) {
    return Lembar(
      judul: _modeUbah ? 'Ubah kontak' : 'Tambah kontak',
      subjudul: 'Kontak dipakai untuk mengelompokkan utang dan piutang.',
      anak: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _nama,
            textCapitalization: TextCapitalization.words,
            style: appText(13),
            decoration: gayaInput('Nama, misal: Budi Santoso'),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
          if (_error != null) ...[
            const SizedBox(height: 6),
            Text(_error!, style: appText(10.5, color: AppColors.red)),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _telepon,
            keyboardType: TextInputType.phone,
            style: appText(13),
            decoration: gayaInput('Nomor telepon (opsional)'),
          ),
          const SizedBox(height: 16),
          PillButton(
            label: _modeUbah ? 'Simpan perubahan' : 'Simpan kontak',
            icon: Icons.check_rounded,
            onTap: _simpan,
          ),
          if (_modeUbah) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _hapus,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: AppColors.red,
              ),
              label: Text(
                'Hapus kontak',
                style: appText(12, weight: 600, color: AppColors.red),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class ProfilSheet extends StatelessWidget {
  const ProfilSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Lembar(
      judul: 'Profil',
      anak: Column(
        children: [
          const AvatarInisial(
            nama: 'Agus Supartana',
            size: 64,
            radius: 20,
            background: AppColors.lime,
          ),
          const SizedBox(height: 14),
          Text('I Gede Agus Supartana', style: appText(15, weight: 700)),
          const SizedBox(height: 3),
          Text('2401020105', style: appText(11, color: AppColors.muted)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.soft,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.school_outlined,
                  size: 18,
                  color: AppColors.muted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pemrograman Mobile TI PAGI1',
                        style: appText(11, weight: 600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'UAS 2026 · Catatan Utang Piutang',
                        style: appText(9.5, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: PillButton(
              label: 'Tutup',
              onTap: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}
