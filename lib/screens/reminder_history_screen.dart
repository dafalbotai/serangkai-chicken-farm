import 'package:material_ui/material_ui.dart';
import '../services/notification_service.dart';
import '../state/farm_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/lucide_icons.dart';

class ReminderHistoryScreen extends StatefulWidget {
  final FarmStore store;
  const ReminderHistoryScreen({super.key, required this.store});

  @override
  State<ReminderHistoryScreen> createState() => _ReminderHistoryScreenState();
}

class _ReminderHistoryScreenState extends State<ReminderHistoryScreen> {
  String _filter = 'semua';
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final activeCount = widget.store.activeReminderCount;
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        FarmTopHeader(store: widget.store),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Pusat Pengingat Gradasi Terracotta
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppColors.heroTerracottaGradient,
                  borderRadius: BorderRadius.circular(24),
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
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'ALARM SUARA TERJADWAL',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Text(
                          '$activeCount Aktif',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFFFE8DE),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Pusat Pengingat',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      'Notifikasi suara otomatis 07.00 & 19.00 WIB + siklus penetasan H+4, H+18, H+21.',
                      style: TextStyle(fontSize: 12, color: Color(0xFFFFE8DE)),
                    ),
                    const SizedBox(height: 8),
                    const SquigglyWaveProgress(
                      progress: 0.75,
                      activeColor: Colors.white,
                      trackColor: Color(0x44FFFFFF),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: () async {
                        await AppNotificationService.instance.showTestNotification();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Uji notifikasi suara dikirim ke perangkat.'),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.secondary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      icon: const AppLucideIcon(
                        LucideGlyph.volume2,
                        size: 16,
                        color: AppColors.secondary,
                      ),
                      label: const Text('Uji Notifikasi Suara',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              const Text(
                'Jadwal Tugas Peternak',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.ink),
              ),
              const SizedBox(height: 8),
              ...widget.store.pengingatList.map((p) {
                final selesai = p.status == 'selesai';
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: selesai ? Colors.white.withValues(alpha: 0.65) : AppColors.surfaceLow,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.outline),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${p.idBatch} • ${p.jenis}',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 12.5,
                                decoration: selesai ? TextDecoration.lineThrough : null,
                                color: AppColors.ink,
                              ),
                            ),
                            Text(
                              p.jadwalWaktu,
                              style: const TextStyle(fontSize: 11, color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => widget.store.togglePengingatSelesai(p),
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              selesai ? AppColors.tertiarySoft : AppColors.primary,
                          foregroundColor: selesai ? AppColors.tertiary : Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          selesai ? 'Selesai' : 'Tandai Selesai',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Riwayat & Laporan',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.ink),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: widget.store.isSyncing
                        ? null
                        : () async {
                            final msg = await widget.store.syncToSheets();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(SnackBar(content: Text(msg)));
                            }
                          },
                    icon: const AppLucideIcon(
                      LucideGlyph.sheet,
                      size: 15,
                      color: AppColors.primary,
                    ),
                    label: const Text('Sync Sheets',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              Wrap(
                spacing: 6,
                children: [
                  _filterChip('semua', 'Semua'),
                  _filterChip('produksi', 'Produksi'),
                  _filterChip('penetasan', 'Penetasan'),
                  _filterChip('pakan', 'Pakan'),
                  _filterChip('mutasi', 'Mutasi'),
                ],
              ),
              const SizedBox(height: 8),
              TextField(
                onChanged: (v) => setState(() => _query = v.toLowerCase()),
                decoration: const InputDecoration(
                  prefixIcon: Padding(
                    padding: EdgeInsets.all(12),
                    child: AppLucideIcon(LucideGlyph.search, size: 18, color: AppColors.muted),
                  ),
                  hintText: 'Cari ID catatan...',
                ),
              ),
              const SizedBox(height: 10),
              ..._buildFilteredLogs(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _filterChip(String id, String label) {
    final active = _filter == id;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: active ? Colors.white : AppColors.ink,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
      onSelected: (_) => setState(() => _filter = id),
    );
  }

  List<Widget> _buildFilteredLogs() {
    final items = <Widget>[];
    if (_filter == 'semua' || _filter == 'produksi') {
      for (final p in widget.store.produksiList) {
        if (_query.isEmpty || p.idProduksi.toLowerCase().contains(_query)) {
          items.add(_logCard(
            p.idProduksi,
            '${p.butirTelur} Butir • Hen Day ${p.henDay}%',
            '${p.tanggal} • Tetas ${p.diteteskan} • Jual ${p.dijual}',
          ));
        }
      }
    }
    if (_filter == 'semua' || _filter == 'penetasan') {
      for (final b in widget.store.batchList) {
        if (_query.isEmpty || b.idBatch.toLowerCase().contains(_query)) {
          items.add(_logCard(
            b.idBatch,
            '${b.jumlahButir} Butir • Status: ${b.status}',
            'Masuk ${b.tanggalMasuk} • H+4 ${b.tanggalTeropong}',
          ));
        }
      }
    }
    if (_filter == 'semua' || _filter == 'pakan') {
      for (final pk in widget.store.pakanList) {
        if (_query.isEmpty || pk.idCatatan.toLowerCase().contains(_query)) {
          items.add(_logCard(
            pk.idCatatan,
            '${pk.totalKg.toStringAsFixed(2)} Kg (${pk.totalGram} gr)',
            '${pk.tanggal} • Mgg ${pk.kategoriMinggu} • ${pk.populasiEkor} ekor DOC',
          ));
        }
      }
    }
    if (_filter == 'semua' || _filter == 'mutasi') {
      for (final m in widget.store.mutasiList) {
        if (_query.isEmpty || m.idMutasi.toLowerCase().contains(_query)) {
          items.add(_logCard(
            m.idMutasi,
            '${m.jenis} (${m.jumlah} ekor)',
            '${m.tanggal} • ${m.keterangan}',
          ));
        }
      }
    }
    if (items.isEmpty) {
      items.add(const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: Text('Tidak ada catatan yang cocok.')),
      ));
    }
    return items;
  }

  Widget _logCard(String title, String main, String sub) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(main,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 12, color: AppColors.primary)),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
        ],
      ),
    );
  }
}
