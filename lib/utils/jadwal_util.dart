/// Fungsi bantu untuk perbandingan waktu pada pengecekan bentrok jadwal.
class JadwalUtil {
  static const _namaHari = [
    'Senin',
    'Selasa',
    'Rabu',
    'Kamis',
    'Jumat',
    'Sabtu',
    'Minggu',
  ];

  /// Nama hari (Indonesia) dari sebuah tanggal. DateTime.weekday: 1 = Senin.
  static String namaHari(DateTime tanggal) => _namaHari[tanggal.weekday - 1];

  /// Waktu dinyatakan dalam menit sejak pukul 00:00.
  static int menitDalamHari(DateTime waktu) => waktu.hour * 60 + waktu.minute;

  /// Dua rentang waktu bentrok jika saling beririsan.
  /// Rentang yang hanya bersentuhan (selesai 10:00, mulai 10:00) tidak bentrok.
  static bool beririsan(num mulaiA, num selesaiA, num mulaiB, num selesaiB) {
    return mulaiA < selesaiB && selesaiA > mulaiB;
  }
}