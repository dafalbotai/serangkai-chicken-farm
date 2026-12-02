import 'package:material_ui/material_ui.dart';
import '../state/farm_store.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/lucide_icons.dart';

class AccountScreen extends StatefulWidget {
  final FarmStore store;
  const AccountScreen({super.key, required this.store});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  late TextEditingController _sheetCtrl;

  @override
  void initState() {
    super.initState();
    _sheetCtrl = TextEditingController(text: widget.store.spreadsheetId);
  }

  @override
  void dispose() {
    _sheetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.store.user;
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
                'Akun Peternak & Integrasi',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.ink),
              ),
              const SizedBox(height: 12),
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
                      children: [
                        const CircleAvatar(
                          radius: 24,
                          backgroundColor: AppColors.primary,
                          child: AppLucideIcon(LucideGlyph.user, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                user?.name ?? 'Peternak',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, fontSize: 16),
                              ),
                              Text(
                                '${user?.email ?? '-'} • Kontak: [REAL DATA]',
                                style: const TextStyle(fontSize: 12, color: AppColors.muted),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.tertiaryContainer,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: const Text(
                        'Terverifikasi: Peternak Utama',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.tertiary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // Integrasi Google Sheets
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.tertiarySoft,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.tertiary),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        AppLucideIcon(LucideGlyph.sheet, size: 17, color: AppColors.tertiary),
                        SizedBox(width: 6),
                        Text(
                          'Integrasi Google Sheets',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: AppColors.tertiary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tab: produksi_telur, batch_penetasan, standar_pakan, catatan_pakan, pengingat, mutasi_populasi',
                      style: TextStyle(fontSize: 11.5, color: AppColors.ink),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _sheetCtrl,
                      onChanged: widget.store.setSpreadsheetId,
                      decoration: const InputDecoration(
                        labelText: 'Google Spreadsheet ID',
                        hintText: 'Tempel ID atau klik Buat Sheet Baru',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.store.lastSyncMessage,
                      style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: widget.store.isSyncing
                                ? null
                                : () async {
                                    final msg = await widget.store.syncToSheets();
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(SnackBar(content: Text(msg)));
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.tertiary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18)),
                            ),
                            child: const Text('Sinkron Sekarang',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: widget.store.isSyncing
                                ? null
                                : () async {
                                    final msg = await widget.store.createAndLinkSpreadsheet();
                                    _sheetCtrl.text = widget.store.spreadsheetId;
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(SnackBar(content: Text(msg)));
                                    }
                                  },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.tertiary,
                              side: const BorderSide(color: AppColors.tertiary),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18)),
                            ),
                            child: const Text('Buat Sheet Baru',
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.outline),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Notifikasi Suara Otomatis',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                    ),
                    SizedBox(height: 6),
                    Text(
                      '• Pengingat Pagi: 07.00 WIB — Aktif (Bersuara)\n'
                      '• Pengingat Sore: 19.00 WIB — Aktif (Bersuara)\n'
                      '• Siklus Tetas (H+4, H+18, H+21) — Aktif otomatis',
                      style: TextStyle(fontSize: 12, color: AppColors.muted, height: 1.5),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: OutlinedButton.icon(
                  onPressed: widget.store.openTutorial,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.outline),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                  ),
                  icon: const AppLucideIcon(LucideGlyph.helpCircle,
                      size: 17, color: AppColors.primary),
                  label: const Text('Lihat Panduan Aplikasi',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton.icon(
                  onPressed: widget.store.logout,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.dangerContainer,
                    foregroundColor: AppColors.secondary,
                    side: const BorderSide(color: AppColors.secondary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(23)),
                  ),
                  icon: const AppLucideIcon(LucideGlyph.logOut,
                      size: 17, color: AppColors.secondary),
                  label: const Text('Keluar dari Akun',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
