import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/notifikasi_model.dart';

class NotifikasiService {
  NotifikasiService._();

  static Future<List<NotifikasiItem>> getNotifikasiList({
    String? tipe,
    int? isRead,
  }) async {
    final query = <String, String>{};

    if (tipe != null && tipe.isNotEmpty && tipe != 'semua') {
      query['tipe'] = tipe;
    }

    if (isRead != null) {
      query['is_read'] = isRead.toString();
    }

    final response = await ApiClient.get(
      ApiConfig.notifikasi,
      queryParams: query,
    );

    if (response is! Map || response['data'] is! List) {
      throw const FormatException(
        'Format respons daftar notifikasi dari backend tidak valid.',
      );
    }

    return (response['data'] as List).map((item) {
      return NotifikasiItem.fromJson(item as Map<String, dynamic>);
    }).toList();
  }

  static Future<int> getUnreadCount() async {
    final response = await ApiClient.get(ApiConfig.notifikasiUnreadCount);

    if (response is! Map || response['data'] == null) {
      throw const FormatException('Respons jumlah notifikasi tidak valid.');
    }

    final data = response['data'];

    final dynamic value = data is Map ? data['unread_count'] : data;

    final count = int.tryParse(value?.toString() ?? '');

    if (count == null || count < 0) {
      throw const FormatException(
        'Jumlah notifikasi dari backend tidak valid.',
      );
    }

    return count;
  }

  static Future<void> markAllAsRead() async {
    await ApiClient.patch(ApiConfig.notifikasiReadAll);
  }

  static Future<void> markAsRead(int id) async {
    await ApiClient.patch(ApiConfig.notifikasiRead(id));
  }

  static Future<void> deleteNotifikasi(int id) async {
    await ApiClient.delete(ApiConfig.notifikasiDelete(id));
  }
}
