import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../models/dokumen_model.dart';
class DokumenService {
 static String get url => '${ApiConfig.baseUrl}/dokumen-saya';
 static Future<List<DokumenItem>> getDokumenList({String? filter}) async {
 final r = await ApiClient.get(url);
 if (r is! Map || r['data'] is! List) throw const FormatException('Respons dokumen tidak valid');
 return (r['data'] as List).map((e) => DokumenItem.fromJson(Map<String,dynamic>.from(e as Map))).toList();
 }
 static Future<DokumenItem> detail(int id) async {
 final r = await ApiClient.get('$url/$id');
 return DokumenItem.fromJson(Map<String,dynamic>.from(r['data'] as Map));
 }
}
