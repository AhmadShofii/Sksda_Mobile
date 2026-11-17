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
}
