/// Format tanggal lokal YYYY-MM-DD (dilarang memakai toIso8601String() UTC).
String fm(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

/// Tambah hari pada string YYYY-MM-DD secara lokal.
String addDaysLocal(String ymd, int days) {
  final parts = ymd.split('-');
  if (parts.length != 3) return ymd;
  final d = DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]) + days,
  );
  return fm(d);
}

String todayLocal() => fm(DateTime.now());

class StandarPakan {
  final String idStandar; // SP-01 s/d SP-08
  final int minggu; // 1..8
  final String rentangHari;
  int gramPerEkor;
  final String sumber;

  StandarPakan({
    required this.idStandar,
    required this.minggu,
    required this.rentangHari,
    required this.gramPerEkor,
    required this.sumber,
  });

  Map<String, dynamic> toJson() => {
        'id_standar': idStandar,
        'minggu': minggu,
        'rentang_hari': rentangHari,
        'gram_per_ekor': gramPerEkor,
        'sumber': sumber,
      };

  factory StandarPakan.fromJson(Map<String, dynamic> j) => StandarPakan(
        idStandar: j['id_standar'] as String,
        minggu: j['minggu'] as int,
        rentangHari: j['rentang_hari'] as String,
        gramPerEkor: j['gram_per_ekor'] as int,
        sumber: j['sumber'] as String,
      );
}

class ProduksiTelur {
  final String idProduksi; // PRD-YYYYMMDD-NN
  final String tanggal;
  final int umurMinggu;
  final int populasiEkor;
  final int butirTelur;
  final int ayamTidakBertelur;
  final double henDay; // V-07: 1 desimal
  final int diteteskan;
  final int dijual;
  final bool isSample;

  ProduksiTelur({
    required this.idProduksi,
    required this.tanggal,
    required this.umurMinggu,
    required this.populasiEkor,
    required this.butirTelur,
    required this.ayamTidakBertelur,
    required this.henDay,
    required this.diteteskan,
    required this.dijual,
    this.isSample = false,
  });

  Map<String, dynamic> toJson() => {
        'id_produksi': idProduksi,
        'tanggal': tanggal,
        'umur_minggu': umurMinggu,
        'populasi_ekor': populasiEkor,
        'butir_telur': butirTelur,
        'ayam_tidak_bertelur': ayamTidakBertelur,
        'hen_day': henDay,
        'diteteskan': diteteskan,
        'dijual': dijual,
        'is_sample': isSample,
      };

  factory ProduksiTelur.fromJson(Map<String, dynamic> j) => ProduksiTelur(
        idProduksi: j['id_produksi'] as String,
        tanggal: j['tanggal'] as String,
        umurMinggu: j['umur_minggu'] as int,
        populasiEkor: j['populasi_ekor'] as int,
        butirTelur: j['butir_telur'] as int,
        ayamTidakBertelur: j['ayam_tidak_bertelur'] as int,
        henDay: (j['hen_day'] as num).toDouble(),
        diteteskan: j['diteteskan'] as int,
        dijual: j['dijual'] as int,
        isSample: (j['is_sample'] as bool?) ?? false,
      );
}

class BatchPenetasan {
  final String idBatch; // B-YYYYMMDD-NN
  final String tanggalMasuk;
  final int jumlahButir;
  final String tanggalTeropong; // H+4
  final String tanggalLockdown; // H+18
  final String tanggalMenetas; // H+21
  int? fertil;
  int? infertil;
  int? menetas;
  int? gagalMenetas;
  int? mortalitasDoc;
  String status; // aktif | selesai | gagal_total
  String catatanInsiden;
  final bool isSample;

  BatchPenetasan({
    required this.idBatch,
    required this.tanggalMasuk,
    required this.jumlahButir,
    required this.tanggalTeropong,
    required this.tanggalLockdown,
    required this.tanggalMenetas,
    this.fertil,
    this.infertil,
    this.menetas,
    this.gagalMenetas,
    this.mortalitasDoc,
    this.status = 'aktif',
    this.catatanInsiden = '',
    this.isSample = false,
  });

  bool get teropongSudah => fertil != null && infertil != null; // V-10: 1x per batch

  Map<String, dynamic> toJson() => {
        'id_batch': idBatch,
        'tanggal_masuk': tanggalMasuk,
        'jumlah_butir': jumlahButir,
        'tanggal_teropong': tanggalTeropong,
        'tanggal_lockdown': tanggalLockdown,
        'tanggal_menetas': tanggalMenetas,
        'fertil': fertil,
        'infertil': infertil,
        'menetas': menetas,
        'gagal_menetas': gagalMenetas,
        'mortalitas_doc': mortalitasDoc,
        'status': status,
        'catatan_insiden': catatanInsiden,
        'is_sample': isSample,
      };

  factory BatchPenetasan.fromJson(Map<String, dynamic> j) => BatchPenetasan(
        idBatch: j['id_batch'] as String,
        tanggalMasuk: j['tanggal_masuk'] as String,
        jumlahButir: j['jumlah_butir'] as int,
        tanggalTeropong: j['tanggal_teropong'] as String,
        tanggalLockdown: j['tanggal_lockdown'] as String,
        tanggalMenetas: j['tanggal_menetas'] as String,
        fertil: j['fertil'] as int?,
        infertil: j['infertil'] as int?,
        menetas: j['menetas'] as int?,
        gagalMenetas: j['gagal_menetas'] as int?,
        mortalitasDoc: j['mortalitas_doc'] as int?,
        status: (j['status'] as String?) ?? 'aktif',
        catatanInsiden: (j['catatan_insiden'] as String?) ?? '',
        isSample: (j['is_sample'] as bool?) ?? false,
      );
}

class CatatanPakan {
  final String idCatatan; // PK-YYYYMMDD-NN
  final String tanggal;
  final int populasiEkor;
  final int kategoriMinggu; // V-02: 1..8
  final String idStandar;
  final int standarGram;
  final int totalGram; // V-08 bulat
  final double totalKg; // V-08 2 desimal
  final int porsiPagiGram;
  final int porsiSoreGram;
  final bool isSample;

  CatatanPakan({
    required this.idCatatan,
    required this.tanggal,
    required this.populasiEkor,
    required this.kategoriMinggu,
    required this.idStandar,
    required this.standarGram,
    required this.totalGram,
    required this.totalKg,
    required this.porsiPagiGram,
    required this.porsiSoreGram,
    this.isSample = false,
  });

  Map<String, dynamic> toJson() => {
        'id_catatan': idCatatan,
        'tanggal': tanggal,
        'populasi_ekor': populasiEkor,
        'kategori_minggu': kategoriMinggu,
        'id_standar': idStandar,
        'standar_gram': standarGram,
        'total_gram': totalGram,
        'total_kg': totalKg,
        'porsi_pagi_gram': porsiPagiGram,
        'porsi_sore_gram': porsiSoreGram,
        'is_sample': isSample,
      };

  factory CatatanPakan.fromJson(Map<String, dynamic> j) => CatatanPakan(
        idCatatan: j['id_catatan'] as String,
        tanggal: j['tanggal'] as String,
        populasiEkor: j['populasi_ekor'] as int,
        kategoriMinggu: j['kategori_minggu'] as int,
        idStandar: j['id_standar'] as String,
        standarGram: j['standar_gram'] as int,
        totalGram: j['total_gram'] as int,
        totalKg: (j['total_kg'] as num).toDouble(),
        porsiPagiGram: j['porsi_pagi_gram'] as int,
        porsiSoreGram: j['porsi_sore_gram'] as int,
        isSample: (j['is_sample'] as bool?) ?? false,
      );
}

class MutasiPopulasi {
  final String idMutasi; // MUT-YYYYMMDD-NN
  final String tanggal;
  final String jenis; // doc_masuk | kematian | penyesuaian_induk
  final int jumlah;
  final int populasiBertelur;
  final int populasiDoc;
  final String keterangan;
  final bool isSample;

  MutasiPopulasi({
    required this.idMutasi,
    required this.tanggal,
    required this.jenis,
    required this.jumlah,
    required this.populasiBertelur,
    required this.populasiDoc,
    required this.keterangan,
    this.isSample = false,
  });

  Map<String, dynamic> toJson() => {
        'id_mutasi': idMutasi,
        'tanggal': tanggal,
        'jenis': jenis,
        'jumlah': jumlah,
        'populasi_bertelur': populasiBertelur,
        'populasi_doc': populasiDoc,
        'keterangan': keterangan,
        'is_sample': isSample,
      };

  factory MutasiPopulasi.fromJson(Map<String, dynamic> j) => MutasiPopulasi(
        idMutasi: j['id_mutasi'] as String,
        tanggal: j['tanggal'] as String,
        jenis: j['jenis'] as String,
        jumlah: j['jumlah'] as int,
        populasiBertelur: j['populasi_bertelur'] as int,
        populasiDoc: j['populasi_doc'] as int,
        keterangan: j['keterangan'] as String,
        isSample: (j['is_sample'] as bool?) ?? false,
      );
}

class PengingatItem {
  final String idPengingat; // PG-YYYYMMDD-NN-URUTAN
  final String idBatch;
  final String jenis;
  final String jadwalWaktu;
  String status; // aktif | selesai
  String? selesaiPada;

  PengingatItem({
    required this.idPengingat,
    required this.idBatch,
    required this.jenis,
    required this.jadwalWaktu,
    this.status = 'aktif',
    this.selesaiPada,
  });

  Map<String, dynamic> toJson() => {
        'id_pengingat': idPengingat,
        'id_batch': idBatch,
        'jenis': jenis,
        'jadwal_waktu': jadwalWaktu,
        'status': status,
        'selesai_pada': selesaiPada,
      };

  factory PengingatItem.fromJson(Map<String, dynamic> j) => PengingatItem(
        idPengingat: j['id_pengingat'] as String,
        idBatch: j['id_batch'] as String,
        jenis: j['jenis'] as String,
        jadwalWaktu: j['jadwal_waktu'] as String,
        status: (j['status'] as String?) ?? 'aktif',
        selesaiPada: j['selesai_pada'] as String?,
      );
}

/// Validasi aturan bisnis kandang dan penetasan.
class FarmValidators {
  static String? validateProduksi({
    required int populasi,
    required int butir,
    required int diteteskan,
    required int dijual,
  }) {
    if (populasi <= 0) return 'Populasi induk harus lebih dari 0 ekor.';
    if (butir < 0 || butir > populasi) {
      return 'Jumlah butir harus di antara 0 sampai populasi ($populasi).';
    }
    if (diteteskan < 0 || dijual < 0) {
      return 'Jumlah diteteskan dan dijual tidak boleh negatif.';
    }
    if (diteteskan + dijual != butir) {
      return 'Ditetaskan ($diteteskan) + Dijual ($dijual) harus sama dengan total butir ($butir).';
    }
    return null;
  }

  static String? validateTeropong({
    required BatchPenetasan batch,
    required int fertil,
    required int infertil,
  }) {
    if (batch.teropongSudah) {
      return 'Teropong H+4 hanya boleh dilakukan 1 kali per batch.';
    }
    if (fertil < 0 || infertil < 0) return 'Angka tidak boleh negatif.';
    if (fertil + infertil != batch.jumlahButir) {
      return 'Fertil ($fertil) + Infertil ($infertil) harus sama dengan jumlah butir (${batch.jumlahButir}).';
    }
    return null;
  }

  static String? validateHasilAkhir({
    required BatchPenetasan batch,
    required int menetas,
    required int gagal,
    required int mortalitas,
    required String status,
    required String catatan,
  }) {
    if (menetas < 0 || gagal < 0 || mortalitas < 0) {
      return 'Angka tidak boleh negatif.';
    }
    if (menetas + gagal + mortalitas > batch.jumlahButir) {
      return 'Menetas + Gagal + Mortalitas tidak boleh melebihi ${batch.jumlahButir} butir.';
    }
    if (status == 'gagal_total' && catatan.trim().isEmpty) {
      return 'Status gagal total wajib mengisi catatan insiden.';
    }
    return null;
  }

  static String? validatePakan({required int populasi, required int minggu}) {
    if (populasi <= 0) return 'Populasi DOC harus lebih dari 0 ekor.';
    if (minggu < 1 || minggu > 8) {
      return 'Sistem hanya menghitung pakan DOC umur 1–8 minggu.';
    }
    return null;
  }
}
