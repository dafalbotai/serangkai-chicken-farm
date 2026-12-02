import 'package:material_ui/material_ui.dart';
import '../models/farm_models.dart';
import '../state/farm_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class FeedScreen extends StatefulWidget {
  final FarmStore store;
  const FeedScreen({super.key, required this.store});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  late TextEditingController _popCtrl;
  late TextEditingController _umurCtrl;
  int _selectedMinggu = 1;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _popCtrl = TextEditingController(text: widget.store.populasiDoc.toString());
    _umurCtrl = TextEditingController(text: '1');
  }

  @override
  void dispose() {
    _popCtrl.dispose();
    _umurCtrl.dispose();
    super.dispose();
  }

  Future<void> _hitungDanSimpan() async {
    final pop = int.tryParse(_popCtrl.text.trim()) ?? 0;
    final mgg = int.tryParse(_umurCtrl.text.trim()) ?? _selectedMinggu;
    final err = await widget.store.addCatatanPakan(
      tanggal: todayLocal(),
      populasiDocInput: pop,
      minggu: mgg,
    );
    if (!mounted) return;
    setState(() => _errorMsg = err);
    if (err == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kebutuhan pakan disimpan.')),
      );
    }
  }

  Future<void> _editStandarDialog(StandarPakan std) async {
    final ctrl = TextEditingController(text: std.gramPerEkor.toString());
    final res = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Ubah Standar Minggu ${std.minggu}'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Gram per ekor per hari'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, int.tryParse(ctrl.text.trim())),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (res != null && res > 0) {
      await widget.store.updateStandarPakan(std.minggu, res);
    }
  }

  @override
  Widget build(BuildContext context) {
    final popPreview = int.tryParse(_popCtrl.text.trim()) ?? widget.store.populasiDoc;
    final mggPreview = (_selectedMinggu >= 1 && _selectedMinggu <= 8) ? _selectedMinggu : 1;
    final stdAktif = widget.store.standarPakan.firstWhere((e) => e.minggu == mggPreview);
    final totalGram = (popPreview > 0 ? popPreview : 0) * stdAktif.gramPerEkor;
    final totalKg = totalGram / 1000.0;
    final pagi = (totalGram / 2).round();
    final sore = totalGram - pagi;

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
                'PAKAN DOC & STANDAR TAKARAN',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.secondary,
                ),
              ),
              const Text(
                'Kalkulator & Standar Pakan',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 12),

              // Hero Kebutuhan Pakan Hari Ini
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFF5D08A)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceHigh,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'KEBUTUHAN HARI INI',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Minggu ke-$mggPreview • Sesuai Standar',
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.tertiary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${totalKg.toStringAsFixed(2)} Kg / hari ($totalGram gr)',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const SquigglyWaveProgress(
                      progress: 0.5,
                      activeColor: AppColors.secondary,
                      trackColor: Color(0x33AC3400),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '07:00 PAGI (50%)',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.secondary,
                                  ),
                                ),
                                Text(
                                  '$pagi gr (${(pagi / 1000).toStringAsFixed(2)} Kg)',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  '19:00 SORE (50%)',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.tertiary,
                                  ),
                                ),
                                Text(
                                  '$sore gr (${(sore / 1000).toStringAsFixed(2)} Kg)',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Form Hitung Pakan DOC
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
                      'Hitung Kebutuhan Pakan DOC (1–8 Minggu)',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _popCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (_) => setState(() {}),
                            decoration: const InputDecoration(labelText: 'Populasi DOC (ekor)'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _umurCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: (v) {
                              final n = int.tryParse(v);
                              setState(() {
                                if (n != null && n >= 1 && n <= 8) _selectedMinggu = n;
                              });
                            },
                            decoration: const InputDecoration(labelText: 'Umur (1–8 mgg)'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: widget.store.standarPakan.map((std) {
                        final active = _selectedMinggu == std.minggu;
                        return ChoiceChip(
                          label: Text('Mgg ${std.minggu} (${std.gramPerEkor}g)'),
                          selected: active,
                          selectedColor: AppColors.primary,
                          labelStyle: TextStyle(
                            color: active ? Colors.white : AppColors.ink,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                          onSelected: (_) => setState(() {
                            _selectedMinggu = std.minggu;
                            _umurCtrl.text = std.minggu.toString();
                            _errorMsg = null;
                          }),
                        );
                      }).toList(),
                    ),
                    if (_errorMsg != null) ...[
                      const SizedBox(height: 8),
                      Text(_errorMsg!,
                          style: const TextStyle(color: AppColors.danger, fontSize: 12)),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton(
                        onPressed: _hitungDanSimpan,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        child: const Text('Hitung & Simpan Pakan',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Tabel Standar Pakan lengkap 8 minggu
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
                      'Standar Pakan Harian (Minggu 1–8)',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.ink,
                      ),
                    ),
                    const Text(
                      'Sumber: PT Charoen Pokphand & SMK PP Negeri Padang Mengatas',
                      style: TextStyle(fontSize: 11, color: AppColors.muted),
                    ),
                    const SizedBox(height: 10),
                    ...widget.store.standarPakan.map((std) {
                      final isCurr = std.minggu == mggPreview;
                      final totKg = ((popPreview > 0 ? popPreview : 0) * std.gramPerEkor) / 1000;
                      return InkWell(
                        onTap: () => _editStandarDialog(std),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: isCurr ? const Color(0xFFFEF3C7) : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  'Minggu ${std.minggu} (${std.rentangHari})',
                                  style: TextStyle(
                                    fontWeight: isCurr ? FontWeight.w800 : FontWeight.w600,
                                    fontSize: 12,
                                    color: isCurr ? AppColors.primary : AppColors.ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${std.gramPerEkor} gr/ekor  •  ${totKg.toStringAsFixed(2)} Kg',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                  color: AppColors.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
