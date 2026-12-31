import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
const apiBase=String.fromEnvironment('API_BASE',defaultValue:'http://10.0.2.2:8000');
void main()=>runApp(const PlatformApp());
class PlatformApp extends StatelessWidget{const PlatformApp({super.key});@override Widget build(BuildContext context)=>MaterialApp(title:'Open Source App Platform',theme:ThemeData(colorSchemeSeed:Colors.indigo,useMaterial3:true),home:const TasksPage());}
class TasksPage extends StatefulWidget{const TasksPage({super.key});@override State<TasksPage> createState()=>_TasksPageState();}
class _TasksPageState extends State<TasksPage>{
 List<dynamic> tasks=[];final controller=TextEditingController();String error='';bool loading=false;
 Future<void> load()async{setState(() { loading=true; error=''; });try{final r=await http.get(Uri.parse('$apiBase/api/tasks'));if(r.statusCode!=200)throw Exception('HTTP ${r.statusCode}');setState(()=>tasks=jsonDecode(r.body) as List<dynamic>);}catch(_){setState(()=>error='เชื่อมต่อ API ไม่ได้ ตรวจสอบ API_BASE และเครือข่าย');}finally{setState(()=>loading=false);}}
 Future<void> add()async{final title=controller.text.trim();if(title.isEmpty)return;final r=await http.post(Uri.parse('$apiBase/api/tasks'),headers:{'Content-Type':'application/json'},body:jsonEncode({'title':title,'description':'','completed':false}));if(r.statusCode==201){controller.clear();await load();}}
 Future<void> toggle(Map<String,dynamic> t)async{await http.patch(Uri.parse('$apiBase/api/tasks/${t['id']}'),headers:{'Content-Type':'application/json'},body:jsonEncode({'completed':!(t['completed'] as bool)}));await load();}
 @override void initState(){super.initState();load();}@override void dispose(){controller.dispose();super.dispose();}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Project Dashboard'),actions:[IconButton(onPressed:load,icon:const Icon(Icons.refresh))]),body:Padding(padding:const EdgeInsets.all(16),child:Column(children:[TextField(controller:controller,decoration:const InputDecoration(labelText:'งานใหม่',border:OutlineInputBorder()),onSubmitted:(_)=>add()),const SizedBox(height:8),SizedBox(width:double.infinity,child:FilledButton(onPressed:add,child:const Text('เพิ่มงาน'))),if(loading)const LinearProgressIndicator(),if(error.isNotEmpty)Text(error,style:const TextStyle(color:Colors.red)),Expanded(child:ListView(children:tasks.map((raw){final t=Map<String,dynamic>.from(raw as Map);return CheckboxListTile(title:Text(t['title'] as String),value:t['completed'] as bool,onChanged:(_)=>toggle(t));}).toList()))])));
}
