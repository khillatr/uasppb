import 'package:flutter_test/flutter_test.dart';
import 'package:uasppb/models/room_model.dart';

void main() {
  test('Room dibuat dengan nilai default yang benar', () {
    const room = Room(id: '5B104', nama: 'Ruang 5B104');
    expect(room.kapasitas, 0);
    expect(room.fasilitas, isEmpty);
  });
}
