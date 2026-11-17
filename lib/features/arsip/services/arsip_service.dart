import 'dart:typed_data';

import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/arsip_model.dart';

class ArsipService {
  ArsipService._();

  static Future<List<ArsipItem>> getArsipList({
    String? search,
    String? jenis,
    String? tahun,
  }) async {
    final query = <String, String>{};

    if (search != null && search.isNotEmpty) {
      query['search'] = search;
    }

    if (jenis != null && jenis.isNotEmpty) {
      query['jenis'] = jenis;
    }

    if (tahun != null && tahun.isNotEmpty) {
      query['tahun'] = tahun;
    }

    final response = await ApiClient.get(ApiConfig.arsip, queryParams: query);

    if (response is! Map || response['data'] is! List) {
      throw const FormatException(
        'Format respons daftar arsip dari backend tidak valid.',
      );
    }

    final data = response['data'] as List;

    return data.asMap().entries.map((entry) {
      return ArsipItem.fromJson(entry.value as Map<String, dynamic>, entry.key);
    }).toList();
  }

  static Future<Uint8List> downloadArsipFile(int id) {
    return ApiClient.downloadBytes(ApiConfig.arsipFile(id));
  }
}
