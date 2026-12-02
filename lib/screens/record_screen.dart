import 'package:material_ui/material_ui.dart';
import '../models/farm_models.dart';
import '../state/farm_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class RecordScreen extends StatefulWidget {
  final FarmStore store;
  const RecordScreen({super.key, required this.store});

  @override
  State<RecordScreen> createState() => _RecordScreenState();
}

class _RecordScreenState extends State<RecordScreen> {
  static const _umurPresets = [24, 28, 32, 36, 40, 52];

  late TextEditingController _prUmur;
  late TextEditingController _prPop;
  final _prButir = TextEditingController(text: '78');
  final _prTetas = TextEditingController(text: '16');
  final _prJual = TextEditingController(text: '62');
  String? _prErr;

  final _peButir = TextEditingController(text: '16');
  String? _peErr;

  String _mutJenis = 'doc_masuk';
  final _mutJml = TextEditingController(text: '50');
  final _mutKet = TextEditingController();
  String? _mutErr;

  @override
  void initState() {
    super.initState();
    _prUmur = TextEditingController(text: '32');
    _prPop = TextEditingController(text: widget.store.populasiInduk.toString());
  }

  @override
  void dispose() {
    _prUmur.dispose();
    _prPop.dispose();
    _prButir.dispose();
    _prTetas.dispose();
    _prJual.dispose();
    _peButir.dispose();
    _mutJml.dispose();
    _mutKet.dispose();
    super.dispose();
  }

  void _setUmur(int mgg) {
    final safe = mgg < 1 ? 1 : mgg;
    setState(() {
      _prUmur.text = safe.toString();
    });
  }

  Future<void> _simpanProduksi() async {
    final err = await widget.store.addProduksi(
      tanggal: todayLocal(),
      umurMinggu: int.tryParse(_prUmur.text.trim()) ?? 0,
      populasi: int.tryParse(_prPop.text.trim()) ?? 0,
      butir: int.tryParse(_prButir.text.trim()) ?? 0,
      diteteskan: int.tryParse(_prTetas.text.trim()) ?? 0,
      dijual: int.tryParse(_prJual.text.trim()) ?? 0,
    );
    if (!mounted) return;
    setState(() => _prErr = err);
    if (err == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produksi telur berhasil disimpan.')),
      );
    }
  }

  Future<void> _simpanBatch() async {
    final err = await widget.store.addBatch(
      tanggalMasuk: todayLocal(),
      jumlahButir: int.tryParse(_peButir.text.trim()) ?? 0,
    );
    if (!mounted) return;
    setState(() => _peErr = err);
    if (err == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Batch baru & jadwal 21 hari dibuat.')),
      );
    }
  }

  Future<void> _simpanMutasi() async {
    final err = await widget.store.addMutasi(
      tanggal: todayLocal(),
      jenis: _mutJenis,
      jumlah: int.tryParse(_mutJml.text.trim()) ?? 0,
      keterangan: _mutKet.text,
    );
    if (!mounted) return;
    setState(() => _mutErr = err);
    if (err == null) {
      _mutKet.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mutasi populasi diperbarui.')),
      );
    }
  }

  Future<void> _dialogTeropong(BatchPenetasan b) async {
    final fCtrl = TextEditingController();
    final iCtrl = TextEditingController();
    String? err;
    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: Text('Teropong H+4 (${b.idBatch})'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Total butir masuk: ${b.jumlahButir} butir (1 kali per batch)'),
              const SizedBox(height: 10),
              TextField(
                controller: fCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Fertil (ada urat)'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: iCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Infertil / kosong'),
              ),
              if (err != null) ...[
                const SizedBox(height: 8),
                Text(err!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                final res = await widget.store.updateTeropong(
                  b,
                  int.tryParse(fCtrl.text.trim()) ?? -1,
                  int.tryParse(iCtrl.text.trim()) ?? -1,
                );
                if (res != null) {
                  setSt(() => err = res);
                } else if (ctx.mounted) {
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Kunci Teropong'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _dialogHasilAkhir(BatchPenetasan b) async {
    final mCtrl = TextEditingController(text: '0');
    final gCtrl = TextEditingController(text: '0');
    final dCtrl = TextEditingController(text: '0');
    final catCtrl = TextEditingController();
    String status = 'selesai';
    String? err;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: Text('Hasil Akhir H+21 (${b.idBatch})'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: mCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Menetas hidup (DOC)'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: gCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Gagal menetas'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: dCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Mortalitas DOC'),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(value: 'selesai', child: Text('Selesai')),
                    DropdownMenuItem(value: 'gagal_total', child: Text('Gagal Total')),
                  ],
                  onChanged: (v) => setSt(() => status = v ?? 'selesai'),
                  decoration: const InputDecoration(labelText: 'Status Batch'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: catCtrl,
                  decoration: const InputDecoration(labelText: 'Catatan insiden (wajib jika gagal total)'),
                ),
                if (err != null) ...[
                  const SizedBox(height: 8),
                  Text(err!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () async {
                final res = await widget.store.updateHasilAkhir(
                  batch: b,
                  menetas: int.tryParse(mCtrl.text.trim()) ?? -1,
                  gagal: int.tryParse(gCtrl.text.trim()) ?? -1,
                  mortalitas: int.tryParse(dCtrl.text.trim()) ?? -1,
                  status: status,
                  catatan: catCtrl.text,
                );
                if (res != null) {
                  setSt(() => err = res);
                } else if (ctx.mounted) {
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Simpan Hasil'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sub = widget.store.catatSubTab;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        FarmTopHeader(store: widget.store),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Pencatatan & Penetasan',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLow,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Row(
                  children: [
                    _segBtn(0, 'Catat Telur', sub == 0),
                    _segBtn(1, 'Mesin Tetas', sub == 1),
                    _segBtn(2, 'Mutasi', sub == 2),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                child: sub == 0
                    ? _buildCatatTelur()
                    : sub == 1
                        ? _buildMesinTetas()
                        : _buildMutasi(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _segBtn(int idx, String label, bool active) {
    return Expanded(
      child: GestureDetector(
        onTap: () => widget.store.setCatatSubTab(idx),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? Colors.white : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCatatTelur() {
    final pop = int.tryParse(_prPop.text.trim()) ?? 0;
    final butir = int.tryParse(_prButir.text.trim()) ?? 0;
    final tetas = int.tryParse(_prTetas.text.trim()) ?? 0;
    final jual = int.tryParse(_prJual.text.trim()) ?? 0;
    final umurCurr = int.tryParse(_prUmur.text.trim()) ?? 32;
    final hd = pop > 0 ? ((butir / pop) * 100) : 0.0;
    final alokasiOk = (tetas + jual == butir) && butir >= 0;

    return Column(
      key: const ValueKey('tab_telur'),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppColors.heroAmberGradient,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'RASIO HEN DAY HARIAN',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    '${hd.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: const Text(
                      'Target > 80%',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.tertiary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SquigglyWaveProgress(progress: hd / 100),
              const SizedBox(height: 4),
              Text(
                'Produksi: $butir butir • Populasi: $pop ekor • Tidak bertelur: ${(pop - butir).clamp(0, 99999)}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceLow,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Form Panen Harian',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _prPop,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Populasi Induk Bertelur (ekor)'),
              ),
              const SizedBox(height: 10),
              // Umur ayam: bisa ketik manual atau klik tombol pilihan per minggu.
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _prUmur,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(labelText: 'Umur Induk (minggu)'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filledTonal(
                    onPressed: () => _setUmur(umurCurr - 1),
                    style: IconButton.styleFrom(backgroundColor: AppColors.surfaceHigh),
                    icon: const Text('-1', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  IconButton.filledTonal(
                    onPressed: () => _setUmur(umurCurr + 1),
                    style: IconButton.styleFrom(backgroundColor: AppColors.surfaceHigh),
                    icon: const Text('+1', style: TextStyle(fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: _umurPresets.map((mgg) {
                  final selected = umurCurr == mgg;
                  return ChoiceChip(
                    label: Text('$mgg mgg'),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : AppColors.ink,
                    ),
                    onSelected: (_) => _setUmur(mgg),
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _prButir,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(labelText: 'Butir Dipanen Hari Ini'),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Alokasi Telur',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: alokasiOk
                                ? AppColors.tertiaryContainer
                                : AppColors.dangerContainer,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            alokasiOk ? 'Sesuai ($butir/$butir)' : '${tetas + jual}/$butir',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: alokasiOk ? AppColors.tertiary : AppColors.secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _prTetas,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(labelText: 'Ditetaskan (~20 induk)'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _prJual,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(labelText: 'Dijual (jamu/warung)'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_prErr != null) ...[
                const SizedBox(height: 8),
                Text(_prErr!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
              ],
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: _simpanProduksi,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ink,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                  ),
                  child: const Text('Simpan Catatan Produksi',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMesinTetas() {
    return Column(
      key: const ValueKey('tab_tetas'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceLow,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Tambah Batch Penetasan Baru',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _peButir,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Jumlah butir masuk mesin'),
              ),
              if (_peErr != null) ...[
                const SizedBox(height: 6),
                Text(_peErr!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
              ],
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 42,
                child: ElevatedButton(
                  onPressed: _simpanBatch,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(21)),
                  ),
                  child: const Text('Mulai Batch & Buat Jadwal 21 Hari',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ...widget.store.batchList.map((b) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${b.idBatch} (${b.jumlahButir} butir)',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                      ),
                      Chip(
                        label: Text(b.status.toUpperCase(),
                            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
                        backgroundColor: b.status == 'aktif'
                            ? const Color(0xFFFEF3C7)
                            : AppColors.tertiarySoft,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _milestoneBox('H+4 Teropong', b.tanggalTeropong, !b.teropongSudah),
                      const SizedBox(width: 6),
                      _milestoneBox('H+18 Lockdown', b.tanggalLockdown, false),
                      const SizedBox(width: 6),
                      _milestoneBox('H+21 Menetas', b.tanggalMenetas, false),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: b.teropongSudah ? null : () => _dialogTeropong(b),
                          child: Text(
                            b.teropongSudah
                                ? 'Teropong (${b.fertil}/${b.infertil})'
                                : 'Input Teropong H+4',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: b.status == 'aktif' ? () => _dialogHasilAkhir(b) : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.secondary,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                            b.status == 'aktif' ? 'Hasil H+21' : 'Menetas: ${b.menetas ?? 0}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _milestoneBox(String label, String date, bool highlight) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: highlight ? const Color(0xFFFEF3C7) : AppColors.surfaceLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: highlight ? AppColors.primaryAmber : AppColors.outline,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(date, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }

  Widget _buildMutasi() {
    return Container(
      key: const ValueKey('tab_mutasi'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mutasi Populasi Harian',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            'Induk saat ini: ${widget.store.populasiInduk} ekor  •  DOC saat ini: ${widget.store.populasiDoc} ekor',
            style: const TextStyle(
                fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _mutJenis,
            isExpanded: true,
            items: const [
              DropdownMenuItem(value: 'doc_masuk', child: Text('DOC Masuk (Mingguan)')),
              DropdownMenuItem(value: 'kematian', child: Text('Kematian / Mortalitas DOC')),
              DropdownMenuItem(value: 'penyesuaian_induk', child: Text('Update Total Induk Bertelur')),
            ],
            onChanged: (v) => setState(() => _mutJenis = v ?? 'doc_masuk'),
            decoration: const InputDecoration(labelText: 'Jenis Mutasi'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _mutJml,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Jumlah (ekor)'),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _mutKet,
            decoration: const InputDecoration(labelText: 'Keterangan'),
          ),
          if (_mutErr != null) ...[
            const SizedBox(height: 8),
            Text(_mutErr!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
          ],
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: _simpanMutasi,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              ),
              child: const Text('Simpan Mutasi Populasi',
                  style: TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}
