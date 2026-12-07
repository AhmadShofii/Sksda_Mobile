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

    final items = <NotifikasiItem>[];
    for (var page = 1; ; page++) {
    query['page'] = page.toString();
    query['per_page'] = '50';
    final response = await ApiClient.get(
      ApiConfig.notifikasi,
      queryParams: query,
    );

    if (response is! Map || response['status'] != true || response['data'] is! List) {
      throw const FormatException(
        'Format respons daftar notifikasi dari backend tidak valid.',
      );
    }

    final pagination = response['pagination'];
    if (pagination is! Map || pagination['current_page'] != page) {
      throw const FormatException('Pagination notifikasi tidak valid.');
    }
    final last = int.tryParse('${pagination['last_page']}');
    if (last == null || last < 0) throw const FormatException('Pagination tidak valid.');
    items.addAll((response['data'] as List).map((item) => NotifikasiItem.fromJson(Map<String, dynamic>.from(item as Map))));
    if (page >= last) return items;
    }
  }

  static Future<int> getUnreadCount() async {
    final response = await ApiClient.get(ApiConfig.notifikasiUnreadCount);

    if (response is! Map || response['status'] != true || response['data'] == null) {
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
    final response = await ApiClient.patch(ApiConfig.notifikasiReadAll);
    if (response is! Map || response['status'] != true) throw const FormatException('Status baca belum dikonfirmasi.');
  }

  static Future<void> markAsRead(int id) async {
    final response = await ApiClient.patch(ApiConfig.notifikasiRead(id));
    if (response is! Map || response['status'] != true) throw const FormatException('Status baca belum dikonfirmasi.');
  }

  static Future<void> deleteNotifikasi(int id) async {
    await ApiClient.delete(ApiConfig.notifikasiDelete(id));
  }
}
