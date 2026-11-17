import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/surat_model.dart';

class PreviewSuratPage extends StatelessWidget {
  final SuratItem surat;

  const PreviewSuratPage({super.key, required this.surat});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Preview Surat Keluar',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textDark,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // BREADCRUMBS & BADGE
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Row(
                  children: [
                    Icon(
                      Icons.arrow_back_ios,
                      size: 12,
                      color: AppColors.primaryBlue,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Surat • Surat Keluar',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.orangeLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Draft',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppColors.orange,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // ACTION BAR
          SizedBox(
            width: double.infinity,
            height: 44,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: null, // Preview tidak boleh mengirim surat tanpa endpoint pengajuan.
              icon: const Icon(
                Icons.send_outlined,
                size: 16,
                color: Colors.white,
              ),
              label: const Text(
                'Ajukan Surat',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 14,
                    color: AppColors.textDark,
                  ),
                  label: const Text(
                    'Edit Surat',
                    style: TextStyle(fontSize: 11, color: AppColors.textDark),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back,
                    size: 14,
                    color: AppColors.textDark,
                  ),
                  label: const Text(
                    'Kembali',
                    style: TextStyle(fontSize: 11, color: AppColors.textDark),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // CARD INFORMASI DOKUMEN
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.description_outlined,
                          size: 18,
                          color: AppColors.primaryBlue,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'INFORMASI DOKUMEN',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.redLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Draft',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: AppColors.red,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 22, color: AppColors.border),

                const Text(
                  'JENIS SURAT',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Surat Undangan Biasa',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 12),

                const Text(
                  'PEMBUAT',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 3),
                const Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 14,
                      color: AppColors.textGrey,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Budi Santoso (Staf TU)',
                      style: TextStyle(fontSize: 12, color: AppColors.textDark),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                const Text(
                  'TANGGAL DIBUAT',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  surat.tanggal,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // CARD LAMPIRAN
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.attach_file,
                          size: 18,
                          color: AppColors.primaryBlue,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'LAMPIRAN',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        '1',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.inputBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.redLight,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Icon(
                          Icons.picture_as_pdf,
                          color: AppColors.red,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Jadwal_Rakor_Konservasi.pdf',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            SizedBox(height: 1),
                            Text(
                              '1.2 MB',
                              style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.remove_red_eye_outlined,
                        size: 18,
                        color: AppColors.textGrey,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // OFFICIAL DOCUMENT PREVIEW PAPER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.zoom_in, size: 18, color: AppColors.textGrey),
                  SizedBox(width: 10),
                  Icon(Icons.zoom_out, size: 18, color: AppColors.textGrey),
                  SizedBox(width: 10),
                  Icon(Icons.aspect_ratio, size: 18, color: AppColors.textGrey),
                ],
              ),
              const Text(
                'Halaman 1 dari 1',
                style: TextStyle(fontSize: 11, color: AppColors.textGrey),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // WHITE PAPER SHEET
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Garuda / Emblem
                const Icon(
                  Icons.shield_outlined,
                  size: 28,
                  color: Colors.black87,
                ),
                const SizedBox(height: 6),
                const Text(
                  'KEMENTERIAN LINGKUNGAN HIDUP DAN KEHUTANAN\n'
                  'DIREKTORAT JENDERAL KONSERVASI SUMBER DAYA ALAM\n'
                  'DAN EKOSISTEM\n'
                  'BALAI KONSERVASI SUMBER DAYA ALAM JAWA TENGAH',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Gedung Manggala Wanabakti Blok I Lt. 3, Jl. Gatot Subroto, Senayan, Jakarta 10270\n'
                  'Telepon: (021) 5731326, Faksimile: (021) 5731326\n'
                  'Website: ksdae.menlhk.go.id, Email: bksdajateng@menlhk.go.id',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 6.5,
                    color: Colors.black54,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                const Divider(thickness: 2, color: Colors.black),
                const SizedBox(height: 8),

                // METADATA ROW
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _docMetaRow('Nomor', ': ${surat.nomor}'),
                          _docMetaRow('Sifat', ': ${surat.klasifikasi}'),
                          _docMetaRow('Lampiran', ': 1 (satu) berkas'),
                          _docMetaRow(
                            'Hal',
                            ': ${surat.perihal}',
                            isBold: true,
                          ),
                        ],
                      ),
                    ),
                    const Text(
                      'Semarang, 24 Oktober 2026',
                      style: TextStyle(fontSize: 8, color: Colors.black87),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // RECIPIENT
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Yth.\n'
                    'Kepala Dinas Lingkungan Hidup Provinsi Jawa Tengah\n'
                    'Kepala Balai Taman Nasional Gunung Merbabu\n'
                    'Bupati Kabupaten Semarang\n'
                    'di Tempat',
                    style: TextStyle(
                      fontSize: 8,
                      color: Colors.black87,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // BODY TEXT
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    surat.isi != null && surat.isi!.isNotEmpty
                        ? surat.isi!
                        : 'Dalam rangka sinkronisasi program kerja pengelolaan kawasan konservasi dan keanekaragaman hayati di wilayah Provinsi Jawa Tengah untuk tahun anggaran 2026, bersama ini kami mengundang Bapak/Ibu untuk hadir pada Rapat Koordinasi yang akan diselenggarakan pada:\n\n'
                              'Hari/Tanggal  : Kamis, 2 November 2026\n'
                              'Waktu         : 09.00 WIB s.d. selesai\n'
                              'Tempat        : Ruang Rapat Utama BKSDA Jawa Tengah\n'
                              'Acara         : Pembahasan Rencana Kerja Tahunan Pengelolaan Kawasan Konservasi\n\n'
                              'Mengingat pentingnya acara tersebut, kami memohon kehadiran Bapak/Ibu tepat pada waktunya. Demikian undangan ini kami sampaikan, atas perhatian dan kehadirannya diucapkan terima kasih.',
                    textAlign: TextAlign.justify,
                    style: const TextStyle(
                      fontSize: 8,
                      color: Colors.black87,
                      height: 1.4,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // SIGNATURE & TTE QR
                Align(
                  alignment: Alignment.centerRight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'Kepala Balai,',
                        style: TextStyle(fontSize: 8, color: Colors.black87),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.black38),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.qr_code_2,
                              size: 36,
                              color: Colors.black87,
                            ),
                            Text(
                              'TTE',
                              style: TextStyle(
                                fontSize: 7,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Ir. Darmanto, M.Si.',
                        style: TextStyle(
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      const Text(
                        'NIP. 19700101 199503 1 001',
                        style: TextStyle(fontSize: 7, color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _docMetaRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 48,
            child: Text(
              label,
              style: const TextStyle(fontSize: 8, color: Colors.black87),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 8,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
