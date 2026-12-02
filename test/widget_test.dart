import 'package:flutter_test/flutter_test.dart';
import 'package:serangkai_app/main.dart';
import 'package:serangkai_app/models/farm_models.dart';
import 'package:serangkai_app/state/farm_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Tanggal lokal fm() dan addDaysLocal() akurat tanpa mundur UTC', () {
    expect(fm(DateTime(2026, 11, 27)), '2026-11-27');
    expect(addDaysLocal('2026-11-27', 4), '2026-12-01');
    expect(addDaysLocal('2026-11-27', 18), '2026-12-15');
    expect(addDaysLocal('2026-11-27', 21), '2026-12-18');
  });

  test('Validasi V-01, V-02, V-03, V-04, V-05, V-06, V-10, V-11 berjalan', () {
    expect(
      FarmValidators.validateProduksi(populasi: 0, butir: 0, diteteskan: 0, dijual: 0),
      isNotNull,
    );
    expect(
      FarmValidators.validateProduksi(populasi: 100, butir: 78, diteteskan: 16, dijual: 62),
      isNull,
    );
    expect(
      FarmValidators.validateProduksi(populasi: 100, butir: 78, diteteskan: 10, dijual: 60),
      isNotNull,
    );
    expect(FarmValidators.validatePakan(populasi: 200, minggu: 9), isNotNull);
    expect(FarmValidators.validatePakan(populasi: 200, minggu: 8), isNull);

    final batch = BatchPenetasan(
      idBatch: 'B-20261127-01',
      tanggalMasuk: '2026-11-27',
      jumlahButir: 16,
      tanggalTeropong: '2026-12-01',
      tanggalLockdown: '2026-12-15',
      tanggalMenetas: '2026-12-18',
    );
    expect(FarmValidators.validateTeropong(batch: batch, fertil: 14, infertil: 2), isNull);
    batch.fertil = 14;
    batch.infertil = 2;
    expect(FarmValidators.validateTeropong(batch: batch, fertil: 14, infertil: 2), isNotNull);
    expect(
      FarmValidators.validateHasilAkhir(
        batch: batch,
        menetas: 0,
        gagal: 16,
        mortalitas: 0,
        status: 'gagal_total',
        catatan: '',
      ),
      isNotNull,
    );
  });

  testWidgets('SerangkaiApp merender LoginScreen dan semua 5 tab tanpa error', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = FarmStore();
    await store.init();
    await tester.pumpWidget(SerangkaiApp(store: store));
    expect(find.text('Masuk dengan Akun Google'), findsOneWidget);

    final demoBtn = find.text('Masuk Mode Lokal (Demo Offline)');
    await tester.ensureVisible(demoBtn);
    await tester.tap(demoBtn);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();

    // Uji semua tab + subtab Mutasi agar MaterialLocalizations terverifikasi di setiap layar
    for (final tab in ['Catat', 'Pakan', 'Pengingat', 'Akun', 'Beranda']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.text('Catat').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mutasi').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
