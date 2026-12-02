import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import '../config/google_config.dart';
import '../models/farm_models.dart';

class GoogleUserProfile {
  final String name;
  final String email;
  final bool isDemoMode;

  const GoogleUserProfile({
    required this.name,
    required this.email,
    this.isDemoMode = false,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'is_demo_mode': isDemoMode,
      };

  factory GoogleUserProfile.fromJson(Map<String, dynamic> j) => GoogleUserProfile(
        name: j['name'] as String,
        email: j['email'] as String,
        isDemoMode: (j['is_demo_mode'] as bool?) ?? false,
      );
}

/// Layanan Login Google + Sync ke Google Sheets API v4 (tanpa server backend).
class GoogleAuthAndSheetsService {
  static const List<String> _scopes = [
    'https://www.googleapis.com/auth/spreadsheets',
    'https://www.googleapis.com/auth/drive.file',
  ];

  bool _initialized = false;
  GoogleSignInAccount? _currentAccount;

  Future<void> _ensureInit() async {
    if (_initialized) return;
    await GoogleSignIn.instance.initialize(
      clientId: kIsWeb && GoogleConfig.isConfigured ? GoogleConfig.webClientId : null,
      serverClientId: !kIsWeb && GoogleConfig.isConfigured ? GoogleConfig.webClientId : null,
    );
    _initialized = true;
  }

  /// Login Google asli (Android & Web).
  Future<GoogleUserProfile> signInWithGoogle() async {
    if (!GoogleConfig.isConfigured) {
      throw Exception(
        'GOOGLE_WEB_CLIENT_ID belum dipasang. '
        'Buat OAuth Client ID di Google Cloud Console lalu isi di lib/config/google_config.dart atau GitHub Secret.',
      );
    }

    await _ensureInit();

    GoogleSignInAccount? account;
    if (GoogleSignIn.instance.supportsAuthenticate()) {
      account = await GoogleSignIn.instance.authenticate(scopeHint: _scopes);
    } else {
      // Pada Flutter Web (FedCM), gunakan attemptLightweightAuthentication + stream.
      final future = GoogleSignIn.instance.attemptLightweightAuthentication(
        reportAllExceptions: true,
      );
      if (future != null) {
        account = await future;
      }
      if (account == null) {
        final completer = Completer<GoogleSignInAccount?>();
        late final StreamSubscription<GoogleSignInAuthenticationEvent> sub;
        sub = GoogleSignIn.instance.authenticationEvents.listen(
          (event) {
            if (event is GoogleSignInAuthenticationEventSignIn) {
              if (!completer.isCompleted) completer.complete(event.user);
              sub.cancel();
            }
          },
          onError: (Object err) {
            if (!completer.isCompleted) completer.completeError(err);
            sub.cancel();
          },
        );
        account = await completer.future.timeout(
          const Duration(seconds: 25),
          onTimeout: () {
            sub.cancel();
            return null;
          },
        );
      }
    }

    if (account == null) {
      throw Exception('Login Google dibatalkan atau jendela pop-up diblokir browser.');
    }

    _currentAccount = account;
    return GoogleUserProfile(
      name: account.displayName ?? 'Peternak',
      email: account.email,
      isDemoMode: false,
    );
  }

  Future<void> signOut() async {
    try {
      await _ensureInit();
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    _currentAccount = null;
  }

  Future<Map<String, String>?> _getAuthHeaders() async {
    await _ensureInit();
    var acc = _currentAccount;
    if (acc == null) {
      try {
        final f = GoogleSignIn.instance.attemptLightweightAuthentication();
        if (f != null) acc = await f;
        _currentAccount = acc;
      } catch (_) {}
    }
    if (acc == null) {
      await signInWithGoogle();
      acc = _currentAccount;
    }
    if (acc == null) return null;
    try {
      return await acc.authorizationClient.authorizationHeaders(
        _scopes,
        promptIfNecessary: true,
      );
    } catch (e) {
      debugPrint('Auth headers error: $e');
      return null;
    }
  }

  Future<String> createFarmSpreadsheet() async {
    final headers = await _getAuthHeaders();
    if (headers == null) {
      throw Exception('Login Google asli diperlukan untuk membuat Google Sheet.');
    }

    final body = jsonEncode({
      'properties': {'title': 'Serangkai_Chicken_Farm_Data'},
      'sheets': [
        {'properties': {'title': 'produksi_telur'}},
        {'properties': {'title': 'batch_penetasan'}},
        {'properties': {'title': 'standar_pakan'}},
        {'properties': {'title': 'catatan_pakan'}},
        {'properties': {'title': 'pengingat'}},
        {'properties': {'title': 'mutasi_populasi'}},
      ],
    });

    final res = await http.post(
      Uri.parse('https://sheets.googleapis.com/v4/spreadsheets'),
      headers: {...headers, 'Content-Type': 'application/json'},
      body: body,
    );
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Gagal membuat spreadsheet (${res.statusCode}): ${res.body}');
    }
    final data = jsonDecode(res.body) as Map<String, dynamic>;
    return data['spreadsheetId'] as String;
  }

  Future<void> syncAllToSheets({
    required String spreadsheetId,
    required List<ProduksiTelur> produksi,
    required List<BatchPenetasan> batches,
    required List<StandarPakan> standar,
    required List<CatatanPakan> pakan,
    required List<PengingatItem> pengingat,
    required List<MutasiPopulasi> mutasi,
  }) async {
    final headers = await _getAuthHeaders();
    if (headers == null) {
      throw Exception('Token Google belum aktif. Masuk dengan Google terlebih dahulu.');
    }

    final updates = [
      {
        'range': 'produksi_telur!A1',
        'values': [
          ['id_produksi', 'tanggal', 'umur_minggu', 'populasi_ekor', 'butir_telur', 'ayam_tidak_bertelur', 'hen_day', 'diteteskan', 'dijual'],
          ...produksi.map((e) => [e.idProduksi, e.tanggal, e.umurMinggu, e.populasiEkor, e.butirTelur, e.ayamTidakBertelur, e.henDay, e.diteteskan, e.dijual]),
        ],
      },
      {
        'range': 'batch_penetasan!A1',
        'values': [
          ['id_batch', 'tanggal_masuk', 'jumlah_butir', 'tanggal_teropong', 'fertil', 'infertil', 'tanggal_lockdown', 'tanggal_menetas', 'menetas', 'gagal_menetas', 'mortalitas_doc', 'status', 'catatan_insiden'],
          ...batches.map((e) => [e.idBatch, e.tanggalMasuk, e.jumlahButir, e.tanggalTeropong, e.fertil ?? '', e.infertil ?? '', e.tanggalLockdown, e.tanggalMenetas, e.menetas ?? '', e.gagalMenetas ?? '', e.mortalitasDoc ?? '', e.status, e.catatanInsiden]),
        ],
      },
      {
        'range': 'standar_pakan!A1',
        'values': [
          ['id_standar', 'minggu', 'rentang_hari', 'gram_per_ekor', 'sumber'],
          ...standar.map((e) => [e.idStandar, e.minggu, e.rentangHari, e.gramPerEkor, e.sumber]),
        ],
      },
      {
        'range': 'catatan_pakan!A1',
        'values': [
          ['id_catatan', 'tanggal', 'populasi_ekor', 'kategori_minggu', 'id_standar', 'standar_gram', 'total_gram', 'total_kg', 'porsi_pagi_gram', 'porsi_sore_gram'],
          ...pakan.map((e) => [e.idCatatan, e.tanggal, e.populasiEkor, e.kategoriMinggu, e.idStandar, e.standarGram, e.totalGram, e.totalKg, e.porsiPagiGram, e.porsiSoreGram]),
        ],
      },
      {
        'range': 'pengingat!A1',
        'values': [
          ['id_pengingat', 'id_batch', 'jenis', 'jadwal_waktu', 'status', 'selesai_pada'],
          ...pengingat.map((e) => [e.idPengingat, e.idBatch, e.jenis, e.jadwalWaktu, e.status, e.selesaiPada ?? '']),
        ],
      },
      {
        'range': 'mutasi_populasi!A1',
        'values': [
          ['id_mutasi', 'tanggal', 'jenis', 'jumlah', 'populasi_bertelur', 'populasi_doc', 'keterangan'],
          ...mutasi.map((e) => [e.idMutasi, e.tanggal, e.jenis, e.jumlah, e.populasiBertelur, e.populasiDoc, e.keterangan]),
        ],
      },
    ];

    final res = await http.post(
      Uri.parse('https://sheets.googleapis.com/v4/spreadsheets/$spreadsheetId/values:batchUpdate'),
      headers: {...headers, 'Content-Type': 'application/json'},
      body: jsonEncode({
        'valueInputOption': 'USER_ENTERED',
        'data': updates,
      }),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Sync Google Sheets gagal (${res.statusCode}): ${res.body}');
    }
  }
}
