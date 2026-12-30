import '../../../core/config/api_config.dart';
import '../../../core/network/api_client.dart';
import '../../tugas/models/tugas_model.dart';
import '../../disposisi/models/disposisi_model.dart';

class DashboardSummary {
  final int tugasAktif;
  final int deadlineHariIni;
  final int disposisiBaru;
  final int menungguReview;

  const DashboardSummary({
    required this.tugasAktif,
    required this.deadlineHariIni,
    required this.disposisiBaru,
    required this.menungguReview,
  });
}

class DashboardRecentDisposisi {
  final int id;
  final String perihal;
  final String pengirim;
  final String waktu;
  final String sifat;

  const DashboardRecentDisposisi({
    required this.id,
    required this.perihal,
    required this.pengirim,
    required this.waktu,
    required this.sifat,
  });
}

class DashboardService {
  DashboardService._();

  static Future<({DashboardSummary summary, List<TugasItem> tasks, List<DashboardRecentDisposisi> recent, List<String> agenda})> load() async {
    final response = await ApiClient.get('${ApiConfig.baseUrl}/dashboard/staff');
    if (response is! Map || response['status'] != true || response['data'] is! Map) {
      throw const FormatException('Respons dashboard tidak valid');
    }
    final data = response['data'] as Map;
    final summary = data['summary'];
    if (summary is! Map || data['tasks'] is! List || data['recent'] is! List || data['agenda'] is! List) {
      throw const FormatException('Data dashboard tidak valid');
    }
    int count(String key) {
      final value = summary[key];
      if (value is! int || value < 0) throw const FormatException('Statistik tidak valid');
      return value;
    }
    final tasks = (data['tasks'] as List).map((row) => TugasItem.fromJson(Map<String, dynamic>.from(row as Map))).toList();
    final recent = (data['recent'] as List).map((row) {
      final id = int.tryParse(row['id'].toString());
      if (id == null || id < 1) throw const FormatException('ID disposisi tidak valid');
      return DashboardRecentDisposisi(id: id, perihal: row['perihal']?.toString() ?? '-', pengirim: row['pengirim']?.toString() ?? '-', waktu: row['created_at']?.toString() ?? '-', sifat: row['sifat_surat']?.toString().toUpperCase() ?? '-');
    }).toList();
    final agenda = (data['agenda'] as List).map((row) {
      if (row is! Map || row['judul'] is! String || row['jam_mulai'] is! String || row['jam_selesai'] is! String) {
        throw const FormatException('Agenda tidak valid');
      }
      return "${row['jam_mulai']} - ${row['jam_selesai']} | ${row['judul']}";
    }).toList();
    return (agenda: agenda, summary: DashboardSummary(tugasAktif: count('tugasAktif'), deadlineHariIni: count('deadlineHariIni'), disposisiBaru: count('disposisiBaru'), menungguReview: count('menungguReview')), tasks: tasks, recent: recent);
  }

  static DashboardSummary calculateSummary(
    List<TugasItem> tasks,
    List<DisposisiItem> disposisi,
  ) {
    final now = DateTime.now();

    final active = tasks.where((t) {
      final status = t.status.trim().toLowerCase();
      return ![
        'selesai',
        'completed',
        'done',
        'dibatalkan',
        'cancelled',
      ].contains(status);
    }).toList();

    final deadlineToday = active.where((t) {
      if (t.deadline == null) return false;
      final date = DateTime.tryParse(t.deadline!);
      return date != null &&
          date.year == now.year &&
          date.month == now.month &&
          date.day == now.day;
    }).length;

    final newDisposisi = disposisi.where((d) {
      final status = d.status.trim().toLowerCase();
      return ['menunggu', 'baru', 'pending'].contains(status);
    }).length;

    final waitingReview = tasks.where((t) {
      final status = t.status.trim().toLowerCase();
      return [
        'menunggu review',
        'review',
        'verifikasi',
        'menunggu verifikasi',
      ].contains(status);
    }).length;

    return DashboardSummary(
      tugasAktif: active.length,
      deadlineHariIni: deadlineToday,
      disposisiBaru: newDisposisi,
      menungguReview: waitingReview,
    );
  }

  static List<DashboardRecentDisposisi> calculateRecentDisposisi(
    List<DisposisiItem> disposisi,
  ) {
    return disposisi.take(3).map((d) {
      return DashboardRecentDisposisi(
        id: d.id,
        perihal: d.perihal,
        pengirim: d.namaPengirim,
        waktu: d.batasWaktu,
        sifat: d.sifat,
      );
    }).toList();
  }

  /// Modul counts are read from existing Staff-authorized endpoints.
  /// A null value means the endpoint could not be read; it is never shown as zero.
  static Future<DashboardModuleStats> loadModuleStats() async {
    Future<int?> pagedTotal(String url) async {
      try {
        final response = await ApiClient.get(
          url,
          queryParams: const {'per_page': '1'},
        );
        if (response is! Map || response['status'] != true) return null;
        final pagination = response['pagination'];
        if (pagination is! Map) return null;
        final total = pagination['total'];
        if (total is int && total >= 0) return total;
        return int.tryParse(total?.toString() ?? '');
      } catch (_) {
        return null;
      }
    }

    Future<int?> patrolTotal() async {
      try {
        final response = await ApiClient.get('${ApiConfig.baseUrl}/laporan-patroli');
        // Backend returns a raw array for this endpoint, not {data, pagination}.
        if (response is List) return response.length;
        return null;
      } catch (_) {
        return null;
      }
    }

    final results = await Future.wait<int?>([
      pagedTotal(ApiConfig.suratMasuk),
      pagedTotal(ApiConfig.suratKeluar),
      pagedTotal(ApiConfig.arsip),
      patrolTotal(),
    ]);

    return DashboardModuleStats(
      suratMasuk: results[0],
      suratKeluar: results[1],
      arsip: results[2],
      laporanPatroli: results[3],
    );
  }
}


class DashboardModuleStats {
  final int? suratMasuk;
  final int? suratKeluar;
  final int? arsip;
  final int? laporanPatroli;

  const DashboardModuleStats({
    required this.suratMasuk,
    required this.suratKeluar,
    required this.arsip,
    required this.laporanPatroli,
  });
}
