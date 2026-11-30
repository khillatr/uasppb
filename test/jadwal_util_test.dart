import 'package:flutter_test/flutter_test.dart';
import 'package:uasppb/utils/jadwal_util.dart';

void main() {
  group('beririsan', () {
    test('rentang yang tumpang tindih bentrok', () {
      expect(JadwalUtil.beririsan(9 * 60, 11 * 60, 10 * 60, 12 * 60), isTrue);
    });

    test('rentang di dalam rentang lain bentrok', () {
      expect(JadwalUtil.beririsan(8 * 60, 12 * 60, 9 * 60, 10 * 60), isTrue);
    });

    test('rentang yang hanya bersentuhan tidak bentrok', () {
      expect(JadwalUtil.beririsan(8 * 60, 10 * 60, 10 * 60, 12 * 60), isFalse);
    });

    test('rentang terpisah tidak bentrok', () {
      expect(JadwalUtil.beririsan(8 * 60, 9 * 60, 13 * 60, 14 * 60), isFalse);
    });
  });

  group('namaHari', () {
    test('Senin sampai Minggu', () {
      expect(JadwalUtil.namaHari(DateTime(2026, 11, 30)), 'Senin');
      expect(JadwalUtil.namaHari(DateTime(2026, 12, 2)), 'Rabu');
      expect(JadwalUtil.namaHari(DateTime(2026, 12, 6)), 'Minggu');
    });
  });

  test('menitDalamHari', () {
    expect(JadwalUtil.menitDalamHari(DateTime(2026, 11, 30, 8, 30)), 510);
  });
}