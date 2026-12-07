import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/storage/auth_storage.dart';
import '../../core/config/api_config.dart';
import '../../core/network/api_client.dart';
import '../../core/theme/app_colors.dart';

String uuid78(){final r=Random.secure();final b=List.generate(16,(_)=>r.nextInt(256));b[6]=(b[6]&15)|64;b[8]=(b[8]&63)|128;final h=b.map((v)=>v.toRadixString(16).padLeft(2,'0')).join();return '${h.substring(0,8)}-${h.substring(8,12)}-${h.substring(12,16)}-${h.substring(16,20)}-${h.substring(20)}';}
String val(Map m,String k)=>m[k]?.toString()??'';
String get patrolUrl=>'${ApiConfig.baseUrl}/laporan-patroli';
class AttachmentButton extends StatefulWidget {
 final String url,name; const AttachmentButton({super.key,required this.url,required this.name});
 @override State<AttachmentButton> createState()=>_AttachmentButtonState();
}
class _AttachmentButtonState extends State<AttachmentButton>{
 bool busy=false;
 Future<void> run(bool preview) async {setState(()=>busy=true);try{final bytes=await ApiClient.downloadBytes(widget.url);if(!mounted)return;
 if(preview && bytes.length>=5 && ascii.decode(bytes.take(5).toList(),allowInvalid:true)=='%PDF-'){await Navigator.push<void>(context,MaterialPageRoute(builder:(_)=>Scaffold(appBar:AppBar(title:Text(widget.name)),body:PdfViewer.data(bytes,sourceName:widget.name))));}
 else if(preview){await showDialog<void>(context:context,builder:(_)=>Dialog(child:InteractiveViewer(child:Image.memory(bytes,errorBuilder:(_,e,s)=>const Padding(padding:EdgeInsets.all(24),child:Text('Preview gambar tidak tersedia. Gunakan unduh.'))))));}
 else {final pdf=bytes.length>=5 && ascii.decode(bytes.take(5).toList(),allowInvalid:true)=='%PDF-'; final safe=widget.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'),'_'); await FilePicker.platform.saveFile(fileName:pdf&&!safe.toLowerCase().endsWith('.pdf')?'$safe.pdf':safe,bytes:bytes);}
 }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Lampiran gagal diakses atau disimpan.')));}finally{if(mounted)setState(()=>busy=false);}}
 @override Widget build(BuildContext context)=>Wrap(children:[TextButton(onPressed:busy?null:()=>run(true),child:const Text('Preview lampiran')),TextButton(onPressed:busy?null:()=>run(false),child:const Text('Unduh lampiran'))]);
}
class ModulePage extends StatefulWidget{
 final bool patrol;const ModulePage({super.key,required this.patrol});
 @override State<ModulePage> createState()=>_ModulePageState();
}
class _ModulePageState extends State<ModulePage> {
 List<Map> rows=[]; bool busy=true, failed=false, deleting=false; DateTime? day;
 int request=0;
 @override void initState(){super.initState();load();}
 Future<void> load() async {
  final ticket=++request; final generation=AuthStorage.generation;
  setState((){busy=true;failed=false;});
  try {final r=await ApiClient.get(widget.patrol?patrolUrl:ApiConfig.jadwalSaya);
   final list=widget.patrol?r:r['agenda']; if(list is! List)throw const FormatException();
   if(mounted&&ticket==request&&generation==AuthStorage.generation)setState(()=>rows=list.map((e)=>Map.from(e as Map)).toList());
  }catch(_){if(mounted&&ticket==request)setState(()=>failed=true);}
  finally{if(mounted&&ticket==request)setState(()=>busy=false);}
 }
 Future<void> edit([Map? row]) async {
  await Navigator.push<void>(context,MaterialPageRoute(builder:(_)=>widget.patrol?const PatrolForm():ScheduleForm(row:row,initialDay:day)));
  if(mounted)await load();
 }
 Future<void> remove(Map row) async {
  if(deleting||val(row,'sumber')!='pribadi'||row['id'] is! int)return;
  final generation=AuthStorage.generation;
  final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Hapus jadwal pribadi?'),content:Text(val(row,'judul')),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Batal')),TextButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Hapus'))]));
  if(!mounted||yes!=true||deleting||!AuthStorage.isLoggedIn||generation!=AuthStorage.generation)return;
  setState(()=>deleting=true);
  try{await ApiClient.delete('${ApiConfig.jadwalSaya}/${row['id']}');if(mounted)await load();}
  catch(_){if(mounted)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Penghapusan belum terkonfirmasi. Muat ulang agenda.')));}
  finally{if(mounted)setState(()=>deleting=false);}
 }
 void detail(Map m){Navigator.push<void>(context,MaterialPageRoute(builder:(_)=>Scaffold(appBar:AppBar(title:Text(widget.patrol?'Detail laporan':'Detail agenda')),body:ListView(padding:const EdgeInsets.all(16),children:[for(final k in (widget.patrol?['petugas','resort','tanggal','catatan','status','dibuatPada']:['judul','tanggal','jamMulai','jamSelesai','lokasi','deskripsi','status','sumber'])) Card(child:ListTile(title:Text(k),subtitle:Text(val(m,k)))),if(widget.patrol&&m['foto'] is List)for(final id in m['foto'] as List)if(id is int)AttachmentButton(url:'$patrolUrl/foto/$id',name:'foto-$id.jpg')]))));}
 @override Widget build(BuildContext context){
 final shown=rows.where((m)=>day==null||val(m,'tanggal')==day!.toIso8601String().substring(0,10)).toList();
 final accent=widget.patrol?AppColors.treeGreen:AppColors.primaryBlue;
 return Scaffold(backgroundColor:AppColors.background,appBar:AppBar(title:Text(widget.patrol?'Laporan Patroli':'Jadwal Staff')),
 floatingActionButton:FloatingActionButton.extended(onPressed:busy||deleting?null:()=>edit(),backgroundColor:accent,foregroundColor:Colors.white,icon:const Icon(Icons.add),label:Text(widget.patrol?'Buat laporan':'Buat jadwal')),
 body:RefreshIndicator(onRefresh:load,child:ListView(physics:const AlwaysScrollableScrollPhysics(),padding:const EdgeInsets.fromLTRB(16,16,16,100),children:[
 Card(color:accent,child:Padding(padding:const EdgeInsets.all(20),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(widget.patrol?'Kegiatan lapangan':'Agenda kegiatan',style:const TextStyle(color:Colors.white,fontSize:20,fontWeight:FontWeight.bold)),const SizedBox(height:8),Text(busy||failed?'Data belum tersedia':'${rows.length} ${widget.patrol?'laporan':'agenda'}',style:const TextStyle(color:Colors.white,fontSize:16))]))),
 if(!widget.patrol)Card(child:Column(children:[CalendarDatePicker(initialDate:day??DateTime.now(),firstDate:DateTime(2000),lastDate:DateTime(2100),onDateChanged:(d)=>setState(()=>day=d)),TextButton(onPressed:()=>setState(()=>day=null),child:const Text('Semua agenda'))])),
 Padding(padding:const EdgeInsets.symmetric(vertical:12),child:Text(widget.patrol?'Daftar laporan':day==null?'Semua agenda':'Agenda ${day!.toIso8601String().substring(0,10)}',style:Theme.of(context).textTheme.titleLarge)),
 if(busy)const Center(child:CircularProgressIndicator())else if(failed)TextButton(onPressed:load,child:const Text('Gagal memuat. Coba lagi'))else if(shown.isEmpty)const Card(child:Padding(padding:EdgeInsets.all(24),child:Text('Belum ada data untuk ditampilkan')))else for(final m in shown)Card(child:Padding(padding:const EdgeInsets.all(12),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[ListTile(contentPadding:EdgeInsets.zero,leading:Icon(widget.patrol?Icons.assignment_outlined:Icons.event_outlined,color:accent),title:Text(val(m,widget.patrol?'catatan':'judul'),maxLines:2,overflow:TextOverflow.ellipsis),subtitle:Text([val(m,'tanggal'),if(!widget.patrol)'${val(m,'jamMulai')} - ${val(m,'jamSelesai')}',val(m,'status'),if(!widget.patrol)val(m,'sumber')].where((v)=>v.isNotEmpty).join(' • ')),onTap:()=>detail(m)),Wrap(spacing:8,children:[TextButton(onPressed:()=>detail(m),child:const Text('Detail')),if(!widget.patrol&&val(m,'sumber')=='pribadi'&&m['id'] is int)...[TextButton(onPressed:deleting?null:()=>edit(m),child:const Text('Edit')),TextButton(onPressed:deleting?null:()=>remove(m),child:const Text('Hapus'))]])])))
 ])));}
}
class ScheduleForm extends StatefulWidget {
 final Map? row; final DateTime? initialDay;
 const ScheduleForm({super.key,this.row,this.initialDay});
 @override State<ScheduleForm> createState()=>_ScheduleFormState();
}
class _ScheduleFormState extends State<ScheduleForm>{
 final key=GlobalKey<FormState>(); final title=TextEditingController(),location=TextEditingController(),description=TextEditingController();
 late DateTime day; String start='08:00',end='09:00'; bool busy=false; bool leaving=false; String? error; late String initial;
 late final int generation=AuthStorage.generation;
 @override void initState(){super.initState();final m=widget.row??{};title.text=val(m,'judul');location.text=val(m,'lokasi');description.text=val(m,'deskripsi');day=DateTime.tryParse(val(m,'tanggal'))??widget.initialDay??DateTime.now();if(widget.row!=null){start=val(m,'jamMulai');end=val(m,'jamSelesai');} initial=snapshot;}
 @override void dispose(){title.dispose();location.dispose();description.dispose();super.dispose();}
 Future<void> pickTime(bool first)async{final parts=(first?start:end).split(':');final t=await showTimePicker(context:context,initialTime:TimeOfDay(hour:int.tryParse(parts.first)??8,minute:int.tryParse(parts.length>1?parts[1]:'0')??0));if(t!=null&&mounted)setState((){final value='${t.hour.toString().padLeft(2,'0')}:${t.minute.toString().padLeft(2,'0')}';if(first){start=value;}else{end=value;}});}
 Future<void> save()async{if(busy||!key.currentState!.validate()||!AuthStorage.isLoggedIn||generation!=AuthStorage.generation)return;if(end.compareTo(start)<=0){setState(()=>error='Jam selesai harus lebih besar dari jam mulai.');return;}final m=widget.row;if(m!=null&&(val(m,'sumber')!='pribadi'||m['id'] is! int))return;setState((){busy=true;error=null;});try{final body={'judul':title.text.trim(),'tanggal':day.toIso8601String().substring(0,10),'jamMulai':start,'jamSelesai':end,'lokasi':location.text.trim(),'deskripsi':description.text.trim(),'jenis':'pribadi'};if(m==null){await ApiClient.post(ApiConfig.jadwalSaya,body:body);}else{await ApiClient.put('${ApiConfig.jadwalSaya}/${m['id']}',body:body);}if(mounted)await finish();}catch(_){if(mounted)setState(()=>error='Penyimpanan belum terkonfirmasi. Kembali dan periksa agenda sebelum mencoba lagi.');}finally{if(mounted)setState(()=>busy=false);}}

 String get snapshot=>jsonEncode([title.text,location.text,description.text,day.toIso8601String(),start,end]);
 Future<void> finish() async {setState(()=>leaving=true);await WidgetsBinding.instance.endOfFrame;if(mounted)Navigator.pop(context);}
 Future<void> exit() async {if(busy||leaving)return;if(snapshot==initial||await _confirmExit(context)){if(mounted&&!busy)await finish();}}
 @override Widget build(BuildContext context){
 final edit=widget.row!=null;
 return PopScope(canPop:leaving,onPopInvokedWithResult:(didPop,_) {if(!didPop)exit();},child:Scaffold(
 backgroundColor:AppColors.background,appBar:AppBar(automaticallyImplyLeading:false,leading:BackButton(onPressed:busy?null:exit),title:Text(edit?'Edit Jadwal':'Buat Jadwal')),
 body:SafeArea(child:Form(key:key,child:ListView(padding:const EdgeInsets.all(16),children:[
 _FormHero(accent:AppColors.primaryBlue,icon:Icons.calendar_month_outlined,title:edit?'Perbarui agenda pribadi':'Rencanakan kegiatan Anda',subtitle:'Agenda pribadi hanya untuk akun Anda.'),
 _FormSection(accent:AppColors.primaryBlue,icon:Icons.event_note_outlined,title:'Informasi kegiatan',children:[
 TextFormField(controller:title,enabled:!busy,maxLength:255,autovalidateMode:AutovalidateMode.onUserInteraction,decoration:_field('Judul kegiatan *',Icons.edit_calendar_outlined),validator:(v)=>v==null||v.trim().isEmpty?'Judul wajib diisi':null),
 _PickerField(label:'Tanggal kegiatan *',value:_dateLabel(context,day),icon:Icons.calendar_today_outlined,onTap:busy?null:()async{final d=await showDatePicker(context:context,initialDate:day,firstDate:DateTime(2000),lastDate:DateTime(2100));if(d!=null&&mounted)setState(()=>day=d);}),
 LayoutBuilder(builder:(context,c){final fields=[_PickerField(label:'Jam mulai *',value:start,icon:Icons.schedule,onTap:busy?null:()=>pickTime(true)),_PickerField(label:'Jam selesai *',value:end,icon:Icons.schedule,onTap:busy?null:()=>pickTime(false))];return c.maxWidth<340?Column(children:[fields[0],const SizedBox(height:12),fields[1]]):Row(children:[Expanded(child:fields[0]),const SizedBox(width:12),Expanded(child:fields[1])]);}),
 if(end.compareTo(start)<=0)const Text('Jam selesai harus lebih besar dari jam mulai.',style:TextStyle(color:AppColors.errorRed)),
 ]),
 _FormSection(accent:AppColors.primaryBlue,icon:Icons.place_outlined,title:'Lokasi & deskripsi',children:[
 TextFormField(controller:location,enabled:!busy,maxLength:255,decoration:_field('Lokasi kegiatan (opsional)',Icons.place_outlined)),
 TextFormField(controller:description,enabled:!busy,minLines:4,maxLines:7,decoration:_field('Deskripsi (opsional)',Icons.notes)),]),
 if(error!=null)_FormNotice(text:error!,error:true),
 const Text('* Wajib diisi'),const SizedBox(height:16),
 _PrimaryAction(accent:AppColors.primaryBlue,busy:busy,label:edit?'Simpan perubahan':'Simpan jadwal',icon:Icons.save_outlined,onPressed:busy||error?.startsWith('Penyimpanan')==true?null:save),
 OutlinedButton(onPressed:busy?null:exit,child:const Text('Batal')),
 ])))));
 }
}
class PatrolForm extends StatefulWidget{const PatrolForm({super.key});@override State<PatrolForm> createState()=>_PatrolFormState();}
class _PatrolFormState extends State<PatrolForm>{final lokasi=TextEditingController(),catatan=TextEditingController();DateTime day=DateTime.now();final key=GlobalKey<FormState>();String uuid=uuid78();List<PlatformFile> photos=[];List<String> photoUuids=[];int uploaded=0;int? report;bool busy=false;bool leaving=false,confirming=false,picking=false;String? failure;late final DateTime initialDay=day;Map<String,dynamic>? payload;
 late final int generation=AuthStorage.generation;
 late final String scope='patrol_retry_v1:${ApiConfig.baseUrl}:${AuthStorage.currentUser?.id}:${AuthStorage.currentUser?.resortId}';
 SharedPreferences? prefs; bool ready=false; bool blocked=false;
 List<String> expectedNames=[]; List<int> expectedSizes=[]; List<String> expectedHashes=[];
 bool get sameSession=>AuthStorage.isLoggedIn && AuthStorage.generation==generation;
 @override void initState(){super.initState();initialDay;restore();}
 Future<void> restore() async {
  try { if(!sameSession) throw StateError('Sesi berubah');
   prefs=await SharedPreferences.getInstance(); await prefs!.reload();
   final raw=prefs!.getString(scope);
   if(raw!=null){final m=jsonDecode(raw) as Map<String,dynamic>;
    payload=Map<String,dynamic>.from(m['payload'] as Map); uuid=payload!['client_uuid'] as String;
    report=m['report'] as int?; uploaded=m['uploaded'] as int;
    photoUuids=List<String>.from(m['photoUuids'] as List);
    expectedNames=List<String>.from(m['names'] as List); expectedSizes=List<int>.from(m['sizes'] as List); expectedHashes=List<String>.from(m['hashes'] as List);
    if(uploaded<0||uploaded>photoUuids.length||photoUuids.length>5||expectedNames.length!=photoUuids.length||expectedSizes.length!=photoUuids.length||expectedHashes.length!=photoUuids.length)throw const FormatException();
    lokasi.text=payload!['lokasi'] as String; catatan.text=payload!['keterangan'] as String; day=DateTime.parse(payload!['tanggal_patroli'] as String);
   }
  }catch(_){blocked=true;}finally{if(mounted)setState(()=>ready=true);}
 }
 Future<void> persist() async {
  if(!sameSession||prefs==null)throw StateError('Sesi berubah');
  if(!await prefs!.setString(scope,jsonEncode({'payload':payload,'report':report,'uploaded':uploaded,'photoUuids':photoUuids,'names':expectedNames,'sizes':expectedSizes,'hashes':expectedHashes})))throw StateError('Penyimpanan retry gagal');
 }
 Future<void> reselect() async {
  final r=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['jpg','jpeg','png'],withData:true,allowMultiple:true);
  if(!mounted||r==null||!sameSession)return;
  final f=r.files;
  if(f.length!=expectedNames.length||List.generate(f.length,(i)=>f[i].name==expectedNames[i]&&f[i].size==expectedSizes[i]&&f[i].bytes!=null&&sha256.convert(f[i].bytes!).toString()==expectedHashes[i]).contains(false)){
   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Pilih kembali semua foto asli dalam urutan semula.')));return;
  }setState(()=>photos=List.of(f));
 }

 @override void dispose(){lokasi.dispose();catatan.dispose();super.dispose();}
 Future<void> submit()async{if(busy||!ready||blocked||!sameSession||!key.currentState!.validate())return; if(payload!=null&&uploaded<photoUuids.length&&photos.length!=photoUuids.length)return;setState((){busy=true;failure=null;});try{if(payload==null){expectedNames=photos.map((p)=>p.name).toList();expectedSizes=photos.map((p)=>p.size).toList();expectedHashes=photos.map((p)=>sha256.convert(p.bytes!).toString()).toList();}payload??={'tanggal_patroli':day.toIso8601String().substring(0,10),'lokasi':lokasi.text.trim(),'keterangan':catatan.text.trim(),'client_uuid':uuid};await persist();if(!sameSession)throw StateError('Sesi berubah');if(report==null){final r=await ApiClient.post(patrolUrl,body:payload!);report=r['data']['id'] as int;await persist();}while(uploaded<photoUuids.length){if(!sameSession)throw StateError('Sesi berubah');final p=photos[uploaded];await ApiClient.uploadMultipartBytes(url:'$patrolUrl/$report/foto',fieldName:'foto',fileName:p.name,fileBytes:p.bytes!,extraFields:{'client_uuid':photoUuids[uploaded]});uploaded++;await persist();if(mounted)setState((){});}if(!sameSession||!await prefs!.remove(scope))throw StateError('Pembersihan retry gagal');if(mounted)await finish();}catch(e){if(mounted)setState(()=>failure=report==null?'Penyimpanan belum terkonfirmasi. Ulangi dengan data yang sama.':'Laporan tersimpan. Ulangi proses unggah atau penyelesaian laporan.');}finally{if(mounted)setState(()=>busy=false);}}

 Future<void> finish() async {setState(()=>leaving=true);await WidgetsBinding.instance.endOfFrame;if(mounted)Navigator.pop(context);}
 Future<void> exit() async {if(busy||picking||confirming||leaving||!ready)return;final dirty=payload!=null||lokasi.text.isNotEmpty||catatan.text.isNotEmpty||photos.isNotEmpty||day!=initialDay;if(!dirty||await _confirmExit(context,retry:payload!=null)){if(mounted&&!busy)await finish();}}
 Future<void> choose() async {if(busy||picking||payload!=null||!sameSession)return;setState(()=>picking=true);try{final r=await FilePicker.platform.pickFiles(type:FileType.custom,allowedExtensions:['jpg','jpeg','png'],withData:true,allowMultiple:true);if(!mounted||r==null||!sameSession)return;if(r.files.length>5||r.files.any((p)=>p.size>5*1024*1024||p.bytes==null||p.size==0)){setState(()=>failure='Maksimal 5 foto, masing-masing 5 MiB dan tidak kosong.');return;}setState((){photos=List.of(r.files);photoUuids=photos.map((_)=>uuid78()).toList();uploaded=0;failure=null;});}catch(_){if(mounted)setState(()=>failure='Foto gagal dipilih. Coba lagi.');}finally{if(mounted)setState(()=>picking=false);}}
 Future<void> chooseOriginal() async {if(picking||busy)return;setState(()=>picking=true);try{await reselect();}catch(_){if(mounted)setState(()=>failure='Foto asli gagal dibuka. Coba lagi.');}finally{if(mounted)setState(()=>picking=false);}}
 Future<void> confirmSubmit() async {if(busy||confirming||picking||!sameSession||!key.currentState!.validate())return;setState(()=>confirming=true);try{final yes=await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:Text(payload==null?'Kirim laporan patroli?':'Lanjutkan pengiriman?'),content:Text(payload==null?'Pastikan tanggal, uraian dan dokumentasi sudah benar.':'Gunakan data dan identitas laporan yang sama untuk melanjutkan.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Periksa kembali')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Lanjutkan'))]));if(mounted&&yes==true&&sameSession)await submit();}finally{if(mounted)setState(()=>confirming=false);}}
 @override Widget build(BuildContext context){
 final locked=busy||picking||confirming||payload!=null;
 final missing=payload!=null&&uploaded<photoUuids.length&&photos.length!=photoUuids.length;
 return PopScope(canPop:leaving,onPopInvokedWithResult:(didPop,_) {if(!didPop)exit();},child:Scaffold(backgroundColor:AppColors.background,appBar:AppBar(automaticallyImplyLeading:false,leading:BackButton(onPressed:exit),title:const Text('Buat Laporan Patroli')),
 body:SafeArea(child:!ready?const Center(child:CircularProgressIndicator()):blocked?const Center(child:Padding(padding:EdgeInsets.all(24),child:Text('Data retry tidak dapat dibaca. Jangan membuat laporan baru sebelum diperiksa.'))):Form(key:key,child:ListView(padding:const EdgeInsets.all(16),children:[
 const _FormHero(accent:AppColors.treeGreen,icon:Icons.forest_outlined,title:'Catat kegiatan lapangan',subtitle:'Dokumentasikan hasil patroli dan kondisi kawasan konservasi.'),
 if(payload!=null)const _FormNotice(text:'Pengiriman sebelumnya belum selesai. Data dikunci agar identitas laporan tetap sama.'),
 _FormSection(accent:AppColors.treeGreen,icon:Icons.event_note_outlined,title:'Informasi patroli',children:[
 _PickerField(label:'Tanggal patroli *',value:_dateLabel(context,day),icon:Icons.calendar_today_outlined,onTap:locked?null:()async{final d=await showDatePicker(context:context,initialDate:day,firstDate:DateTime(2000),lastDate:DateTime(2100));if(d!=null&&mounted)setState(()=>day=d);}),
 TextFormField(controller:lokasi,enabled:!locked,maxLength:255,decoration:_field('Lokasi patroli (opsional)',Icons.place_outlined)),]),
 _FormSection(accent:AppColors.treeGreen,icon:Icons.description_outlined,title:'Uraian kegiatan',children:[TextFormField(controller:catatan,enabled:!locked,minLines:6,maxLines:10,autovalidateMode:AutovalidateMode.onUserInteraction,decoration:_field('Keterangan patroli *',Icons.notes),validator:(s)=>s==null||s.trim().isEmpty||utf8.encode(s).length>65535?'Keterangan wajib dan maksimal 65535 byte':null)]),
 _FormSection(accent:AppColors.treeGreen,icon:Icons.photo_library_outlined,title:'Dokumentasi patroli',children:[
 const Text('Opsional • JPG, JPEG, PNG • maksimal 5 foto, 5 MiB per foto.'),
 OutlinedButton.icon(onPressed:locked?null:choose,icon:const Icon(Icons.add_photo_alternate_outlined),label:Text(picking?'Memilih foto...':photos.isEmpty?'Pilih foto':'Ganti pilihan foto')),
 Text('${payload!=null?photoUuids.length:photos.length} / 5 foto dipilih'),
 if(photos.isNotEmpty)GridView.builder(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),gridDelegate:const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent:150,mainAxisExtent:132,crossAxisSpacing:8,mainAxisSpacing:8),itemCount:photos.length,itemBuilder:(context,i){final p=photos[i];return Column(children:[Expanded(child:Stack(fit:StackFit.expand,children:[ClipRRect(borderRadius:BorderRadius.circular(12),child:Image.memory(p.bytes!,fit:BoxFit.cover,errorBuilder:(_,e,st)=>const Icon(Icons.broken_image))),if(!locked)Align(alignment:Alignment.topRight,child:IconButton.filled(tooltip:'Hapus foto',onPressed:()=>setState((){photos.removeAt(i);photoUuids.removeAt(i);}),icon:const Icon(Icons.close))),if(i<uploaded)const Align(alignment:Alignment.bottomLeft,child:Icon(Icons.check_circle,color:Colors.green))])),Text(p.name,maxLines:1,overflow:TextOverflow.ellipsis)]);}),
 if(missing)...[Text('Pilih kembali semua foto asli dalam urutan semula: ${expectedNames.join(", ")}'),OutlinedButton(onPressed:busy||picking||confirming?null:chooseOriginal,child:const Text('Pilih kembali foto asli'))],
 if(payload!=null||busy)...[LinearProgressIndicator(value:photoUuids.isEmpty?null:uploaded/photoUuids.length),Text('$uploaded dari ${photoUuids.length} foto terunggah')],]),
 if(failure!=null)_FormNotice(text:failure!,error:true),const Text('* Wajib diisi'),const SizedBox(height:16),
 _PrimaryAction(accent:AppColors.treeGreen,busy:busy,label:payload==null?'Kirim laporan':'Lanjutkan / coba lagi',icon:Icons.send_outlined,onPressed:busy||confirming||picking||missing||!sameSession?null:confirmSubmit),OutlinedButton(onPressed:busy||confirming||picking?null:exit,child:const Text('Batal')),
 ])))));
 }
}

Future<bool> _confirmExit(BuildContext context,{bool retry=false}) async => await showDialog<bool>(context:context,builder:(c)=>AlertDialog(title:const Text('Tinggalkan form?'),content:Text(retry?'Data retry tetap tersimpan. Anda perlu memilih kembali foto asli jika melanjutkan nanti.':'Perubahan yang belum disimpan akan hilang.'),actions:[TextButton(onPressed:()=>Navigator.pop(c,false),child:const Text('Tetap di form')),FilledButton(onPressed:()=>Navigator.pop(c,true),child:const Text('Keluar'))]))??false;
String _dateLabel(BuildContext context,DateTime day)=>MaterialLocalizations.of(context).formatMediumDate(day);
InputDecoration _field(String label,IconData icon)=>InputDecoration(labelText:label,prefixIcon:Icon(icon),alignLabelWithHint:true,filled:true,fillColor:AppColors.inputBg,border:OutlineInputBorder(borderRadius:BorderRadius.circular(12)),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(12),borderSide:const BorderSide(color:AppColors.border)));
class _FormHero extends StatelessWidget {
 final Color accent;final IconData icon;final String title,subtitle;
 const _FormHero({required this.accent,required this.icon,required this.title,required this.subtitle});
 @override Widget build(BuildContext context)=>Container(margin:const EdgeInsets.only(bottom:16),padding:const EdgeInsets.all(20),decoration:BoxDecoration(color:accent,borderRadius:BorderRadius.circular(20)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:Colors.white,size:32),const SizedBox(height:12),Text(title,style:const TextStyle(color:Colors.white,fontSize:22,fontWeight:FontWeight.w700)),const SizedBox(height:6),Text(subtitle,style:const TextStyle(color:Colors.white,height:1.4))]));
}
class _FormSection extends StatelessWidget {
 final Color accent;final IconData icon;final String title;final List<Widget> children;
 const _FormSection({required this.accent,required this.icon,required this.title,required this.children});
 @override Widget build(BuildContext context)=>Container(margin:const EdgeInsets.only(bottom:16),padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18),border:Border.all(color:AppColors.border)),child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[Row(children:[Icon(icon,color:accent),const SizedBox(width:10),Expanded(child:Text(title,style:TextStyle(color:accent,fontSize:17,fontWeight:FontWeight.w700)))]),const SizedBox(height:16),for(final child in children)...[child,const SizedBox(height:12)]]));
}
class _PickerField extends StatelessWidget {
 final String label,value;final IconData icon;final VoidCallback? onTap;
 const _PickerField({required this.label,required this.value,required this.icon,required this.onTap});
 @override Widget build(BuildContext context)=>Semantics(button:true,enabled:onTap!=null,child:InkWell(onTap:onTap,borderRadius:BorderRadius.circular(12),child:InputDecorator(decoration:_field(label,icon).copyWith(enabled:onTap!=null,suffixIcon:const Icon(Icons.expand_more)),child:Text(value))));
}
class _FormNotice extends StatelessWidget {
 final String text;final bool error;const _FormNotice({required this.text,this.error=false});
 @override Widget build(BuildContext context)=>Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:error?AppColors.redLight:AppColors.blueLight,borderRadius:BorderRadius.circular(12)),child:Text(text,style:TextStyle(color:error?Colors.red.shade900:AppColors.darkBlueBanner)));
}
class _PrimaryAction extends StatelessWidget {
 final Color accent;final bool busy;final String label;final IconData icon;final VoidCallback? onPressed;
 const _PrimaryAction({required this.accent,required this.busy,required this.label,required this.icon,required this.onPressed});
 @override Widget build(BuildContext context)=>FilledButton.icon(style:FilledButton.styleFrom(backgroundColor:accent,foregroundColor:Colors.white,minimumSize:const Size.fromHeight(52)),onPressed:onPressed,icon:busy?const SizedBox(width:20,height:20,child:CircularProgressIndicator(strokeWidth:2)):Icon(icon),label:Text(busy?'Memproses...':label));
}
