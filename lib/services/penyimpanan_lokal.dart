import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/catatan.dart';
import '../models/kontak.dart';

/// Menyimpan kontak dan catatan di perangkat dengan shared_preferences.
/// Setiap daftar diubah jadi teks JSON lewat toMap, lalu dibaca lagi
/// lewat fromMap saat aplikasi dibuka.
class PenyimpananLokal {
  static const _kunciKontak = 'kontak';
  static const _kunciCatatan = 'catatan';

  /// Null berarti belum pernah ada data tersimpan (aplikasi baru dipasang).
  Future<({List<Kontak> kontak, List<Catatan> catatan})?> muat() async {
    final prefs = await SharedPreferences.getInstance();
    final teksKontak = prefs.getString(_kunciKontak);
    final teksCatatan = prefs.getString(_kunciCatatan);
    if (teksKontak == null || teksCatatan == null) return null;

    final kontak = (jsonDecode(teksKontak) as List)
        .map((item) => Kontak.fromMap(Map<String, Object?>.from(item as Map)))
        .toList();
    final catatan = (jsonDecode(teksCatatan) as List)
        .map((item) => Catatan.fromMap(Map<String, Object?>.from(item as Map)))
        .toList();

    return (kontak: kontak, catatan: catatan);
  }

  Future<void> simpan({
    required List<Kontak> kontak,
    required List<Catatan> catatan,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _kunciKontak,
      jsonEncode(kontak.map((item) => item.toMap()).toList()),
    );
    await prefs.setString(
      _kunciCatatan,
      jsonEncode(catatan.map((item) => item.toMap()).toList()),
    );
  }
}
