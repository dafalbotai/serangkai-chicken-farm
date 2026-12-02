import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/farm_models.dart';
import '../services/google_sheets_service.dart';
import '../services/notification_service.dart';

class FarmStore extends ChangeNotifier {
  static const _storageKey = 'serangkai_flutter_v1';

  final GoogleAuthAndSheetsService _sheetsService = GoogleAuthAndSheetsService();

  GoogleUserProfile? user;
  String spreadsheetId = '';
  bool isSyncing = false;
  bool hasSeenTutorial = false;
  String lastSyncMessage = 'Belum disinkronkan';

  int currentTab = 0; // 0: Beranda, 1: Catat, 2: Pakan, 3: Pengingat, 4: Akun
  int catatSubTab = 0; // 0: Telur, 1: Mesin Tetas, 2: Mutasi

  int populasiInduk = 100;
  int populasiDoc = 200;

  List<StandarPakan> standarPakan = [];
  List<ProduksiTelur> produksiList = [];
  List<BatchPenetasan> batchList = [];
  List<CatatanPakan> pakanList = [];
  List<MutasiPopulasi> mutasiList = [];
  List<PengingatItem> pengingatList = [];

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      try {
        _loadFromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        _seedSampleData();
      }
    } else {
      _seedSampleData();
    }
    await AppNotificationService.instance.init();
    notifyListeners();
  }

  void _seedSampleData() {
    final today = todayLocal();
    final hMin4 = addDaysLocal(today, -4);
    populasiInduk = 100;
    populasiDoc = 200;

    const src = 'PT Charoen Pokphand & SMK PP Negeri Padang Mengatas';
    final grams = [10, 15, 25, 35, 45, 55, 65, 75];
    standarPakan = List.generate(8, (i) {
      final m = i + 1;
      return StandarPakan(
        idStandar: 'SP-0$m',
        minggu: m,
        rentangHari: '${i * 7 + 1}–${m * 7} hari',
        gramPerEkor: grams[i],
        sumber: src,
      );
    });

    produksiList = [
      ProduksiTelur(
        idProduksi: 'PRD-${today.replaceAll('-', '')}-01',
        tanggal: today,
        umurMinggu: 32,
        populasiEkor: 100,
        butirTelur: 78,
        ayamTidakBertelur: 22,
        henDay: 78.0,
        diteteskan: 16,
        dijual: 62,
        isSample: true,
      ),
    ];

    batchList = [
      BatchPenetasan(
        idBatch: 'B-${hMin4.replaceAll('-', '')}-01',
        tanggalMasuk: hMin4,
        jumlahButir: 16,
        tanggalTeropong: addDaysLocal(hMin4, 4),
        tanggalLockdown: addDaysLocal(hMin4, 18),
        tanggalMenetas: addDaysLocal(hMin4, 21),
        isSample: true,
      ),
    ];

    pakanList = [
      CatatanPakan(
        idCatatan: 'PK-${today.replaceAll('-', '')}-01',
        tanggal: today,
        populasiEkor: 200,
        kategoriMinggu: 1,
        idStandar: 'SP-01',
        standarGram: 10,
        totalGram: 2000,
        totalKg: 2.00,
        porsiPagiGram: 1000,
        porsiSoreGram: 1000,
        isSample: true,
      ),
    ];

    mutasiList = [
      MutasiPopulasi(
        idMutasi: 'MUT-${today.replaceAll('-', '')}-01',
        tanggal: today,
        jenis: 'doc_masuk',
        jumlah: 200,
        populasiBertelur: 100,
        populasiDoc: 200,
        keterangan: 'Data contoh awal (DOC masuk Mingguan)',
        isSample: true,
      ),
    ];

    pengingatList = [
      PengingatItem(
        idPengingat: 'PG-${today.replaceAll('-', '')}-01-1',
        idBatch: batchList.first.idBatch,
        jenis: 'Teropong H+4 (1x per batch)',
        jadwalWaktu: '$today 07.00 WIB',
      ),
      PengingatItem(
        idPengingat: 'PG-${today.replaceAll('-', '')}-01-2',
        idBatch: 'HARIAN',
        jenis: 'Cek & Pembalikan Telur (07.00 & 19.00)',
        jadwalWaktu: 'Setiap hari 07.00 & 19.00 WIB',
      ),
    ];
  }

  void _loadFromJson(Map<String, dynamic> j) {
    if (j['user'] != null) {
      user = GoogleUserProfile.fromJson(j['user'] as Map<String, dynamic>);
    }
    spreadsheetId = (j['spreadsheet_id'] as String?) ?? '';
    hasSeenTutorial = (j['has_seen_tutorial'] as bool?) ?? false;
    populasiInduk = (j['populasi_induk'] as int?) ?? 100;
    populasiDoc = (j['populasi_doc'] as int?) ?? 200;
    standarPakan = (j['standar_pakan'] as List)
        .map((e) => StandarPakan.fromJson(e as Map<String, dynamic>))
        .toList();
    produksiList = (j['produksi'] as List)
        .map((e) => ProduksiTelur.fromJson(e as Map<String, dynamic>))
        .toList();
    batchList = (j['batches'] as List)
        .map((e) => BatchPenetasan.fromJson(e as Map<String, dynamic>))
        .toList();
    pakanList = (j['pakan'] as List)
        .map((e) => CatatanPakan.fromJson(e as Map<String, dynamic>))
        .toList();
    mutasiList = (j['mutasi'] as List)
        .map((e) => MutasiPopulasi.fromJson(e as Map<String, dynamic>))
        .toList();
    pengingatList = (j['pengingat'] as List)
        .map((e) => PengingatItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode({
        'user': user?.toJson(),
        'spreadsheet_id': spreadsheetId,
        'has_seen_tutorial': hasSeenTutorial,
        'populasi_induk': populasiInduk,
        'populasi_doc': populasiDoc,
        'standar_pakan': standarPakan.map((e) => e.toJson()).toList(),
        'produksi': produksiList.map((e) => e.toJson()).toList(),
        'batches': batchList.map((e) => e.toJson()).toList(),
        'pakan': pakanList.map((e) => e.toJson()).toList(),
        'mutasi': mutasiList.map((e) => e.toJson()).toList(),
        'pengingat': pengingatList.map((e) => e.toJson()).toList(),
      }),
    );
  }

  void setTab(int idx, {int? subTab}) {
    currentTab = idx;
    if (subTab != null) catatSubTab = subTab;
    notifyListeners();
  }

  void setCatatSubTab(int subTab) {
    catatSubTab = subTab;
    notifyListeners();
  }

  Future<void> completeTutorial() async {
    hasSeenTutorial = true;
    await _save();
    notifyListeners();
  }

  Future<void> openTutorial() async {
    hasSeenTutorial = false;
    notifyListeners();
  }

  Future<String?> loginGoogle() async {
    try {
      user = await _sheetsService.signInWithGoogle();
      await AppNotificationService.instance.requestPermissionAndScheduleDaily();
      await _save();
      notifyListeners();
      return null;
    } catch (e) {
      return 'Google Sign-In belum terhubung ($e). Gunakan Mode Demo Lokal atau pasang Client ID di Google Cloud.';
    }
  }

  Future<void> loginDemoOffline() async {
    user = const GoogleUserProfile(
      name: 'Peternak (A-01)',
      email: 'Mode Lokal Offline',
      isDemoMode: true,
    );
    await AppNotificationService.instance.requestPermissionAndScheduleDaily();
    await _save();
    notifyListeners();
  }

  Future<void> logout() async {
    await _sheetsService.signOut();
    user = null;
    currentTab = 0;
    await _save();
    notifyListeners();
  }

  String _nextSeq(List<String> existingIds, String prefix) {
    final count = existingIds.where((id) => id.startsWith(prefix)).length + 1;
    return count.toString().padLeft(2, '0');
  }

  /// FR-01: Simpan produksi telur harian.
  Future<String?> addProduksi({
    required String tanggal,
    required int umurMinggu,
    required int populasi,
    required int butir,
    required int diteteskan,
    required int dijual,
  }) async {
    final err = FarmValidators.validateProduksi(
      populasi: populasi,
      butir: butir,
      diteteskan: diteteskan,
      dijual: dijual,
    );
    if (err != null) return err;

    final prefix = 'PRD-${tanggal.replaceAll('-', '')}-';
    final id = '$prefix${_nextSeq(produksiList.map((e) => e.idProduksi).toList(), prefix)}';
    final hd = double.parse(((butir / populasi) * 100).toStringAsFixed(1));

    produksiList.insert(
      0,
      ProduksiTelur(
        idProduksi: id,
        tanggal: tanggal,
        umurMinggu: umurMinggu,
        populasiEkor: populasi,
        butirTelur: butir,
        ayamTidakBertelur: populasi - butir,
        henDay: hd,
        diteteskan: diteteskan,
        dijual: dijual,
      ),
    );
    populasiInduk = populasi;
    await _save();
    notifyListeners();
    _tryAutoSync();
    return null;
  }

  /// FR-02: Buat batch penetasan baru + jadwal pengingat otomatis H+4, H+18, H+21.
  Future<String?> addBatch({required String tanggalMasuk, required int jumlahButir}) async {
    if (jumlahButir <= 0) return 'Jumlah butir masuk mesin harus > 0.';
    final prefix = 'B-${tanggalMasuk.replaceAll('-', '')}-';
    final id = '$prefix${_nextSeq(batchList.map((e) => e.idBatch).toList(), prefix)}';

    final h4 = addDaysLocal(tanggalMasuk, 4);
    final h18 = addDaysLocal(tanggalMasuk, 18);
    final h21 = addDaysLocal(tanggalMasuk, 21);

    batchList.insert(
      0,
      BatchPenetasan(
        idBatch: id,
        tanggalMasuk: tanggalMasuk,
        jumlahButir: jumlahButir,
        tanggalTeropong: h4,
        tanggalLockdown: h18,
        tanggalMenetas: h21,
      ),
    );

    final pgPrefix = 'PG-${tanggalMasuk.replaceAll('-', '')}-01';
    pengingatList.insertAll(0, [
      PengingatItem(
        idPengingat: '$pgPrefix-1',
        idBatch: id,
        jenis: 'Teropong H+4 (1x per batch)',
        jadwalWaktu: '$h4 07.00 WIB',
      ),
      PengingatItem(
        idPengingat: '$pgPrefix-2',
        idBatch: id,
        jenis: 'Lockdown / Stop Putar H+18',
        jadwalWaktu: '$h18 07.00 WIB',
      ),
      PengingatItem(
        idPengingat: '$pgPrefix-3',
        idBatch: id,
        jenis: 'Perkiraan Menetas H+21',
        jadwalWaktu: '$h21 07.00 WIB',
      ),
    ]);

    await _save();
    notifyListeners();
    _tryAutoSync();
    return null;
  }

  Future<String?> updateTeropong(BatchPenetasan batch, int fertil, int infertil) async {
    final err = FarmValidators.validateTeropong(batch: batch, fertil: fertil, infertil: infertil);
    if (err != null) return err;
    batch.fertil = fertil;
    batch.infertil = infertil;
    await _save();
    notifyListeners();
    _tryAutoSync();
    return null;
  }

  Future<String?> updateHasilAkhir({
    required BatchPenetasan batch,
    required int menetas,
    required int gagal,
    required int mortalitas,
    required String status,
    required String catatan,
  }) async {
    final err = FarmValidators.validateHasilAkhir(
      batch: batch,
      menetas: menetas,
      gagal: gagal,
      mortalitas: mortalitas,
      status: status,
      catatan: catatan,
    );
    if (err != null) return err;

    batch.menetas = menetas;
    batch.gagalMenetas = gagal;
    batch.mortalitasDoc = mortalitas;
    batch.status = status;
    batch.catatanInsiden = catatan.trim();

    await _save();
    notifyListeners();
    _tryAutoSync();
    return null;
  }

  /// FR-03: Hitung & simpan kebutuhan pakan DOC 1–8 minggu.
  Future<String?> addCatatanPakan({
    required String tanggal,
    required int populasiDocInput,
    required int minggu,
  }) async {
    final err = FarmValidators.validatePakan(populasi: populasiDocInput, minggu: minggu);
    if (err != null) return err;

    final std = standarPakan.firstWhere((e) => e.minggu == minggu);
    final totalGram = populasiDocInput * std.gramPerEkor;
    final totalKg = double.parse((totalGram / 1000).toStringAsFixed(2));
    final pagi = (totalGram / 2).round();
    final sore = totalGram - pagi;

    final prefix = 'PK-${tanggal.replaceAll('-', '')}-';
    final id = '$prefix${_nextSeq(pakanList.map((e) => e.idCatatan).toList(), prefix)}';

    pakanList.insert(
      0,
      CatatanPakan(
        idCatatan: id,
        tanggal: tanggal,
        populasiEkor: populasiDocInput,
        kategoriMinggu: minggu,
        idStandar: std.idStandar,
        standarGram: std.gramPerEkor,
        totalGram: totalGram,
        totalKg: totalKg,
        porsiPagiGram: pagi,
        porsiSoreGram: sore,
      ),
    );
    populasiDoc = populasiDocInput;
    await _save();
    notifyListeners();
    _tryAutoSync();
    return null;
  }

  Future<void> updateStandarPakan(int minggu, int newGram) async {
    if (newGram <= 0) return;
    final std = standarPakan.firstWhere((e) => e.minggu == minggu);
    std.gramPerEkor = newGram;
    await _save();
    notifyListeners();
    _tryAutoSync();
  }

  /// Mutasi populasi harian (DOC masuk / kematian / penyesuaian induk).
  Future<String?> addMutasi({
    required String tanggal,
    required String jenis,
    required int jumlah,
    required String keterangan,
  }) async {
    if (jumlah <= 0) return 'Jumlah mutasi harus > 0.';
    if (jenis == 'doc_masuk') {
      populasiDoc += jumlah;
    } else if (jenis == 'kematian') {
      populasiDoc = (populasiDoc - jumlah).clamp(0, 999999);
    } else if (jenis == 'penyesuaian_induk') {
      populasiInduk = jumlah;
    }

    final prefix = 'MUT-${tanggal.replaceAll('-', '')}-';
    final id = '$prefix${_nextSeq(mutasiList.map((e) => e.idMutasi).toList(), prefix)}';
    mutasiList.insert(
      0,
      MutasiPopulasi(
        idMutasi: id,
        tanggal: tanggal,
        jenis: jenis,
        jumlah: jumlah,
        populasiBertelur: populasiInduk,
        populasiDoc: populasiDoc,
        keterangan: keterangan.trim().isEmpty ? '-' : keterangan.trim(),
      ),
    );
    await _save();
    notifyListeners();
    _tryAutoSync();
    return null;
  }

  Future<void> togglePengingatSelesai(PengingatItem item) async {
    item.status = item.status == 'aktif' ? 'selesai' : 'aktif';
    item.selesaiPada = item.status == 'selesai' ? todayLocal() : null;
    await _save();
    notifyListeners();
  }

  Future<void> setSpreadsheetId(String id) async {
    spreadsheetId = id.trim();
    await _save();
    notifyListeners();
  }

  Future<String> createAndLinkSpreadsheet() async {
    isSyncing = true;
    notifyListeners();
    try {
      spreadsheetId = await _sheetsService.createFarmSpreadsheet();
      await _save();
      await syncToSheets();
      return 'Spreadsheet dibuat & disinkronkan: $spreadsheetId';
    } catch (e) {
      lastSyncMessage = e.toString();
      return e.toString();
    } finally {
      isSyncing = false;
      notifyListeners();
    }
  }

  Future<String> syncToSheets() async {
    if (user == null || user!.isDemoMode) {
      lastSyncMessage = 'Mode Demo Lokal: data tersimpan aman di HP.';
      notifyListeners();
      return lastSyncMessage;
    }
    if (spreadsheetId.isEmpty) {
      lastSyncMessage = 'Isi atau buat Spreadsheet ID terlebih dahulu di menu Akun.';
      notifyListeners();
      return lastSyncMessage;
    }
    isSyncing = true;
    notifyListeners();
    try {
      await _sheetsService.syncAllToSheets(
        spreadsheetId: spreadsheetId,
        produksi: produksiList,
        batches: batchList,
        standar: standarPakan,
        pakan: pakanList,
        pengingat: pengingatList,
        mutasi: mutasiList,
      );
      lastSyncMessage = 'Terakhir sync: ${todayLocal()} (6 tabel OK)';
      return lastSyncMessage;
    } catch (e) {
      lastSyncMessage = 'Sync gagal: $e';
      return lastSyncMessage;
    } finally {
      isSyncing = false;
      notifyListeners();
    }
  }

  void _tryAutoSync() {
    if (user != null && !user!.isDemoMode && spreadsheetId.isNotEmpty) {
      syncToSheets();
    }
  }

  int get activeReminderCount =>
      pengingatList.where((e) => e.status == 'aktif').length;
}
