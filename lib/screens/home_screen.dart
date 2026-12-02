import 'package:material_ui/material_ui.dart';
import '../models/farm_models.dart';
import '../services/notification_service.dart';
import '../state/farm_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/lucide_icons.dart';

class HomeScreen extends StatelessWidget {
  final FarmStore store;
  const HomeScreen({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final latestProd = store.produksiList.isNotEmpty ? store.produksiList.first : null;
    final latestPakan = store.pakanList.isNotEmpty ? store.pakanList.first : null;
    final activeReminders =
        store.pengingatList.where((e) => e.status == 'aktif').take(2).toList();
    final recentMutasi = store.mutasiList.take(2).toList();

    final butir = latestProd?.butirTelur ?? 0;
    final henDay = latestProd?.henDay ?? 0.0;
    final induk = latestProd?.populasiEkor ?? store.populasiInduk;
    final isSample = latestProd?.isSample ?? true;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        FarmTopHeader(store: store),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${todayLocal()}${isSample ? ' • Data Contoh' : ''}',
                          style: const TextStyle(fontSize: 11, color: AppColors.muted),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Halo, ${store.user?.name ?? 'Peternak'}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: store.spreadsheetId.isNotEmpty
                          ? AppColors.tertiarySoft
                          : AppColors.surfaceHigh,
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(
                        color: store.spreadsheetId.isNotEmpty
                            ? AppColors.tertiary
                            : AppColors.outline,
                      ),
                    ),
                    child: Text(
                      store.spreadsheetId.isNotEmpty ? '• Sheets OK' : '• Mode Lokal',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: store.spreadsheetId.isNotEmpty
                            ? AppColors.tertiary
                            : AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Hero Produksi Telur
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppColors.heroAmberGradient,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryAmber.withValues(alpha: 0.25),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'PRODUKSI TELUR HARI INI',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            '${henDay.toStringAsFixed(1)}% HD',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$butir Butir',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Induk Bertelur: $induk Ekor',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Target 80%',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    SquigglyWaveProgress(progress: henDay / 100),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.88),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 15,
                            backgroundColor: AppColors.primary,
                            child: AppLucideIcon(LucideGlyph.egg, size: 15, color: Colors.white),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'DOC Aktif (Anak Ayam)',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          Text(
                            '${store.populasiDoc} Ekor',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              const Text(
                'Aksi Cepat',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _QuickTile(
                    glyph: LucideGlyph.egg,
                    label: 'Catat Telur',
                    sub: 'Panen',
                    bg: AppColors.primary,
                    fg: Colors.white,
                    onTap: () => store.setTab(1, subTab: 0),
                  ),
                  const SizedBox(width: 8),
                  _QuickTile(
                    glyph: LucideGlyph.thermometer,
                    label: 'Mesin Tetas',
                    sub: 'Inkubasi',
                    bg: AppColors.surfaceContainer,
                    fg: AppColors.ink,
                    onTap: () => store.setTab(1, subTab: 1),
                  ),
                  const SizedBox(width: 8),
                  _QuickTile(
                    glyph: LucideGlyph.scale,
                    label: 'Timbang',
                    sub: 'Pakan',
                    bg: AppColors.surfaceContainer,
                    fg: AppColors.ink,
                    onTap: () => store.setTab(2),
                  ),
                  const SizedBox(width: 8),
                  _QuickTile(
                    glyph: LucideGlyph.arrowLeftRight,
                    label: 'Mutasi',
                    sub: 'Populasi',
                    bg: AppColors.dangerContainer,
                    fg: AppColors.secondary,
                    onTap: () => store.setTab(1, subTab: 2),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Total Pakan Hari Ini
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Total Pakan Hari Ini (Mgg ${latestPakan?.kategoriMinggu ?? 1})',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${(latestPakan?.totalKg ?? 0).toStringAsFixed(2)} Kg',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _SplitCard(
                            title: 'Pagi (07.00)',
                            value: '${latestPakan?.porsiPagiGram ?? 0} gr',
                            badgeColor: AppColors.tertiary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SplitCard(
                            title: 'Sore (19.00)',
                            value: '${latestPakan?.porsiSoreGram ?? 0} gr',
                            badgeColor: AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Pengingat Operasi
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Pengingat Operasi',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  TextButton(
                    onPressed: () => store.setTab(3),
                    child: Text('${store.activeReminderCount} Aktif'),
                  ),
                ],
              ),
              if (activeReminders.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: const Text('Semua pengingat hari ini sudah selesai.'),
                )
              else
                ...activeReminders.map(
                  (r) => Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.outline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${r.idBatch} • ${r.jenis}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Jadwal: ${r.jadwalWaktu}',
                          style: const TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  await AppNotificationService.instance.showTestNotification();
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Notifikasi suara diuji & aktif.'),
                                      ),
                                    );
                                  }
                                },
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: AppColors.surfaceContainer,
                                  foregroundColor: AppColors.primary,
                                  side: BorderSide.none,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                icon: const AppLucideIcon(LucideGlyph.volume2,
                                    size: 15, color: AppColors.primary),
                                label: const Text('Uji Suara',
                                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () => store.togglePengingatSelesai(r),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                icon: const AppLucideIcon(LucideGlyph.check,
                                    size: 15, color: Colors.white),
                                label: const Text('Selesai',
                                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLow,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Mutasi Terkini',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...recentMutasi.map(
                      (m) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                '${m.jenis == 'doc_masuk' ? 'DOC Masuk' : m.jenis == 'kematian' ? 'Mortalitas' : 'Induk'}: ${m.keterangan}',
                                style: const TextStyle(fontSize: 12, color: AppColors.muted),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '${m.jenis == 'kematian' ? '-' : '+'}${m.jumlah} ekor',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                                color: m.jenis == 'kematian'
                                    ? AppColors.secondary
                                    : AppColors.tertiary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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

class _QuickTile extends StatelessWidget {
  final LucideGlyph glyph;
  final String label;
  final String sub;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  const _QuickTile({
    required this.glyph,
    required this.label,
    required this.sub,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SmoothPressCard(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              AppLucideIcon(glyph, color: fg, size: 22),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: fg),
              ),
              Text(
                sub,
                style: TextStyle(
                  fontSize: 9.5,
                  color: fg.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SplitCard extends StatelessWidget {
  final String title;
  final String value;
  final Color badgeColor;

  const _SplitCard({
    required this.title,
    required this.value,
    required this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: badgeColor),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
