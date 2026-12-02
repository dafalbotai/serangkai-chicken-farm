import 'package:material_ui/material_ui.dart';
import '../state/farm_store.dart';
import '../theme/app_theme.dart';
import 'lucide_icons.dart';

/// Tutorial ringkas 4 langkah setelah login pertama kali.
class TutorialOverlay extends StatefulWidget {
  final FarmStore store;
  const TutorialOverlay({super.key, required this.store});

  @override
  State<TutorialOverlay> createState() => _TutorialOverlayState();
}

class _TutorialOverlayState extends State<TutorialOverlay> {
  final PageController _pageCtrl = PageController();
  int _idx = 0;

  static const _steps = [
    (
      glyph: LucideGlyph.home,
      title: '1. Beranda & Ringkasan Kandang',
      desc:
          'Pantau produksi telur harian, rasio Hen Day, total DOC aktif, serta porsi pakan pagi dan sore langsung dari satu layar.',
    ),
    (
      glyph: LucideGlyph.clipboardList,
      title: '2. Catat Telur & Mesin Tetas',
      desc:
          'Catat panen harian, atur jumlah telur yang ditetaskan atau dijual, dan pantau jadwal otomatis H+4 teropong, H+18 lockdown, serta H+21 menetas.',
    ),
    (
      glyph: LucideGlyph.scale,
      title: '3. Kalkulator Pakan DOC',
      desc:
          'Hitung takaran pakan anak ayam umur 1–8 minggu sesuai standar resmi, lengkap dengan pembagian 50% pagi dan 50% sore.',
    ),
    (
      glyph: LucideGlyph.bellRing,
      title: '4. Pengingat Suara & Google Sheets',
      desc:
          'Terima pengingat suara otomatis pukul 07.00 & 19.00 WIB, dan sinkronkan seluruh catatan kandang langsung ke Google Sheets Anda.',
    ),
  ];

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _next() {
    if (_idx < _steps.length - 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.store.completeTutorial();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _idx == _steps.length - 1;
    return Material(
      color: Colors.black.withValues(alpha: 0.55),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: AppColors.outline),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Panduan Singkat',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                      TextButton(
                        onPressed: widget.store.completeTutorial,
                        child: const Text(
                          'Lewati',
                          style: TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 255,
                    child: PageView.builder(
                      controller: _pageCtrl,
                      itemCount: _steps.length,
                      onPageChanged: (v) => setState(() => _idx = v),
                      itemBuilder: (context, i) {
                        final s = _steps[i];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 68,
                              height: 68,
                              decoration: BoxDecoration(
                                gradient: AppColors.heroAmberGradient,
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: Center(
                                child: AppLucideIcon(
                                  s.glyph,
                                  size: 32,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              s.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.desc,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.muted,
                                height: 1.45,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_steps.length, (i) {
                      final active = i == _idx;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active ? AppColors.primary : AppColors.outline,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      onPressed: _next,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(23),
                        ),
                      ),
                      child: Text(
                        isLast ? 'Mulai Gunakan Aplikasi' : 'Lanjut',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
