import 'package:flutter/material.dart';
import '../models/dokumen_model.dart';
import '../services/dokumen_service.dart';
import '../../m78/module_pages.dart';
class DetailDokumenPage extends StatelessWidget {
 final DokumenItem dokumen;
 const DetailDokumenPage({super.key,required this.dokumen});
 @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Detail Dokumen')),body: FutureBuilder<DokumenItem>(future: DokumenService.detail(dokumen.id),builder:(context,s){
 if(s.hasError) return const Center(child:Text('Dokumen tidak dapat diakses.'));
 if(!s.hasData) return const Center(child:CircularProgressIndicator());
 final d=s.data!;
 return ListView(padding:const EdgeInsets.all(16),children:[Text(d.judul),Text(d.kode),Text(d.tanggal),Text(d.kategori),Text(d.status),if(d.filePath!=null) AttachmentButton(url:'${DokumenService.url}/${d.id}/file',name:d.filePath!)]);
 }));
}
