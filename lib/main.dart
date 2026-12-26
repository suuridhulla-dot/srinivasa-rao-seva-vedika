import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const saffron=Color(0xFFB65312), dark=Color(0xFF84380B);
Future<void> main() async {
 WidgetsFlutterBinding.ensureInitialized();
 await Supabase.initialize(
  url: const String.fromEnvironment('SUPABASE_URL',defaultValue:'https://zhdqnsoymoubmkywmcnx.supabase.co'),
  anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY',defaultValue:'sb_publishable__uOncZfI9VKf0CJo9QFsRw__fBBFkTe'));
 runApp(const SevaApp());
}
final db=Supabase.instance.client;
class SevaApp extends StatelessWidget {
 const SevaApp({super.key});
 @override Widget build(BuildContext context){
  final t=ThemeData(useMaterial3:true,colorSchemeSeed:saffron);
  return MaterialApp(debugShowCheckedModeBanner:false,title:'శ్రీనివాసరావు సేవా వేదిక',
   theme:t.copyWith(scaffoldBackgroundColor:const Color(0xFFFFFBF6),textTheme:GoogleFonts.notoSansTeluguTextTheme(t.textTheme),
    appBarTheme:const AppBarTheme(backgroundColor:saffron,foregroundColor:Colors.white),
    inputDecorationTheme:InputDecorationTheme(filled:true,fillColor:Colors.white,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14)))),
   home:const SplashPage());
 }
}
class SplashPage extends StatefulWidget {
 const SplashPage({super.key});
 @override State<SplashPage> createState()=>_SplashPageState();
}
class _SplashPageState extends State<SplashPage> {
 @override void initState(){super.initState();Timer(const Duration(seconds:3),(){if(mounted)Navigator.of(context).pushReplacement(MaterialPageRoute(builder:(_)=>const MainPage()));});}
 @override Widget build(BuildContext context)=>Scaffold(
  body:Container(width:double.infinity,height:double.infinity,
   decoration:const BoxDecoration(gradient:LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[dark,saffron,Color(0xFFE18A27)])),
   child:SafeArea(child:Center(child:Column(mainAxisSize:MainAxisSize.min,children:[
    Container(width:190,height:190,decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(32),boxShadow:[BoxShadow(color:Colors.black.withOpacity(.18),blurRadius:18,offset:const Offset(0,8))]),padding:const EdgeInsets.all(8),
     child:ClipRRect(borderRadius:BorderRadius.circular(25),child:Image.asset('assets/ramasena_app_icon.jpg',fit:BoxFit.cover))),
    const SizedBox(height:24),
    const Text('శ్రీనివాసరావు సేవా వేదిక',textAlign:TextAlign.center,style:TextStyle(color:Colors.white,fontSize:25,fontWeight:FontWeight.w900)),
    const SizedBox(height:10),
    const Text('ప్రజల కోసం… ప్రజలతో కలిసి…',style:TextStyle(color:Colors.white70,fontSize:16)),
    const SizedBox(height:30),
    const SizedBox(width:26,height:26,child:CircularProgressIndicator(color:Colors.white,strokeWidth:2.5))
   ]))))
 );
}
class MainPage extends StatefulWidget {const MainPage({super.key}); @override State<MainPage> createState()=>_MainPageState();}
class _MainPageState extends State<MainPage>{
 int tab=0;
 @override Widget build(BuildContext context)=>Scaffold(
  body:SafeArea(child:IndexedStack(index:tab,children:const [HomePage(),NewsPage(),HelpPage()])),
  bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const [
   NavigationDestination(icon:Icon(Icons.home_outlined),label:'హోమ్'),
   NavigationDestination(icon:Icon(Icons.campaign_outlined),label:'వార్తలు'),
   NavigationDestination(icon:Icon(Icons.handshake_outlined),label:'సహాయం')]));
}
class HomePage extends StatelessWidget{
 const HomePage({super.key});
 @override Widget build(BuildContext context)=>ListView(padding:EdgeInsets.zero,children:[
  Container(padding:const EdgeInsets.fromLTRB(20,30,20,26),decoration:const BoxDecoration(gradient:LinearGradient(colors:[dark,saffron,Color(0xFFE18A27)]),borderRadius:BorderRadius.vertical(bottom:Radius.circular(30))),
   child:Column(children:[
    ClipRRect(borderRadius:BorderRadius.circular(22),child:Image.asset('assets/ramasena_app_icon.jpg',width:116,height:116,fit:BoxFit.cover)),
    const SizedBox(height:12),
    const Text('శ్రీనివాసరావు సేవా వేదిక',textAlign:TextAlign.center,style:TextStyle(color:Colors.white,fontSize:24,fontWeight:FontWeight.w900)),
    const SizedBox(height:8),const Text('ప్రజల కోసం… ప్రజలతో కలిసి…',style:TextStyle(color:Colors.white70)),const SizedBox(height:24),
    SizedBox(width:double.infinity,child:FilledButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ComplaintPage())),
     icon:const Icon(Icons.add_circle_outline),label:const Text('మీ సమస్యను తెలియజేయండి'),
     style:FilledButton.styleFrom(backgroundColor:Colors.white,foregroundColor:dark,padding:const EdgeInsets.all(15))))])),
  const Padding(padding:EdgeInsets.fromLTRB(18,24,18,10),child:Text('ముఖ్యమైన విభాగాలు',style:TextStyle(fontSize:21,fontWeight:FontWeight.bold))),
  _Tile(icon:Icons.assignment_outlined,title:'సమస్య / ఫిర్యాదు నమోదు',sub:'మీ సమస్యను మాకు పంపండి',tap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ComplaintPage()))),
  _Tile(icon:Icons.campaign_outlined,title:'వార్తలు & ప్రకటనలు',sub:'తాజా సమాచారం చూడండి',tap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const NewsPage()))),
  const _Tile(icon:Icons.volunteer_activism_outlined,title:'సేవా కార్యక్రమాలు',sub:'ప్రజా సేవే మా లక్ష్యం')]);
}
class _Tile extends StatelessWidget{
 final IconData icon;final String title,sub;final VoidCallback? tap;
 const _Tile({required this.icon,required this.title,required this.sub,this.tap});
 @override Widget build(BuildContext context)=>Card(margin:const EdgeInsets.symmetric(horizontal:16,vertical:6),child:ListTile(leading:Icon(icon,color:saffron,size:30),title:Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),subtitle:Text(sub),trailing:const Icon(Icons.chevron_right),onTap:tap));
}
class ComplaintPage extends StatefulWidget{const ComplaintPage({super.key});@override State<ComplaintPage> createState()=>_ComplaintPageState();}
class _ComplaintPageState extends State<ComplaintPage>{
 final name=TextEditingController(),phone=TextEditingController(),area=TextEditingController(),street=TextEditingController(),details=TextEditingController();
 String category='ఇతర సమస్య';bool busy=false;
 @override void dispose(){name.dispose();phone.dispose();area.dispose();street.dispose();details.dispose();super.dispose();}
 Future<void> submit()async{
  if(name.text.trim().isEmpty||!RegExp(r'^\d{10}$').hasMatch(phone.text.trim())||area.text.trim().isEmpty||street.text.trim().isEmpty||details.text.trim().isEmpty){
   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('అన్ని వివరాలు సరిగా నమోదు చేయండి.')));return;}
  setState(()=>busy=true);
  try{
   await db.from('help_requests').insert({'full_name':name.text.trim(),'phone':phone.text.trim(),'area_name':area.text.trim(),'street_name':street.text.trim(),'category':category,'details':details.text.trim()});
   if(!mounted)return;
   await showDialog<void>(context:context,builder:(_)=>AlertDialog(title:const Text('మీ ఫిర్యాదు అందింది'),content:const Text('మీ సమస్యను మా బృందం పరిశీలిస్తుంది.'),actions:[TextButton(onPressed:()=>Navigator.pop(context),child:const Text('సరే'))]));
   if(mounted)Navigator.pop(context);
  }catch(e){
   debugPrint('Complaint submit error: $e');
   final raw=e.toString();
   final message=(e is SocketException || raw.contains('Failed host lookup') || raw.contains('No address associated with hostname'))
    ? 'ఇంటర్నెట్ DNS కనెక్షన్ అందుబాటులో లేదు. Wi-Fi లేదా మొబైల్ డేటా మార్చి మళ్లీ ప్రయత్నించండి.'
    : (e is PostgrestException ? 'డేటాబేస్ లోపం: ${e.message}' : 'ఫిర్యాదు పంపలేకపోయాం. కొద్దిసేపటి తర్వాత మళ్లీ ప్రయత్నించండి.');
   if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));
  }
  finally{if(mounted)setState(()=>busy=false);}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('సమస్య / ఫిర్యాదు నమోదు')),body:ListView(padding:const EdgeInsets.all(18),children:[
  const Text('Login లేదా OTP అవసరం లేదు.',style:TextStyle(fontSize:17,fontWeight:FontWeight.bold)),const SizedBox(height:8),
  const Text('సమస్య పంపడానికి మాత్రమే ఈ వివరాలు అడుగుతున్నాం.'),const SizedBox(height:18),
  TextField(controller:name,decoration:const InputDecoration(labelText:'పూర్తి పేరు *',prefixIcon:Icon(Icons.person_outline))),
  const SizedBox(height:12),TextField(controller:phone,keyboardType:TextInputType.phone,maxLength:10,decoration:const InputDecoration(labelText:'మొబైల్ నంబర్ *',prefixIcon:Icon(Icons.phone_outlined),counterText:'')),
  const SizedBox(height:12),TextField(controller:area,decoration:const InputDecoration(labelText:'ప్రాంతం పేరు *',prefixIcon:Icon(Icons.location_city_outlined))),
  const SizedBox(height:12),TextField(controller:street,decoration:const InputDecoration(labelText:'వీధి పేరు *',prefixIcon:Icon(Icons.signpost_outlined))),
  const SizedBox(height:12),DropdownButtonFormField<String>(value:category,decoration:const InputDecoration(labelText:'సమస్య రకం'),items:const ['రోడ్డు సమస్య','తాగునీటి సమస్య','విద్యుత్ సమస్య','పారిశుధ్య సమస్య','వైద్య సహాయం','ఇతర సమస్య'].map((v)=>DropdownMenuItem(value:v,child:Text(v))).toList(),onChanged:(v)=>setState(()=>category=v??category)),
  const SizedBox(height:12),TextField(controller:details,minLines:4,maxLines:6,decoration:const InputDecoration(labelText:'మీ సమస్య వివరాలు *',alignLabelWithHint:true)),
  const SizedBox(height:20),SizedBox(height:52,child:FilledButton(onPressed:busy?null:submit,style:FilledButton.styleFrom(backgroundColor:saffron),child:Text(busy?'పంపుతోంది…':'ఫిర్యాదు పంపండి')))]));
}
class NewsPage extends StatefulWidget{const NewsPage({super.key});@override State<NewsPage> createState()=>_NewsPageState();}
class _NewsPageState extends State<NewsPage>{
 late Future<List<Map<String,dynamic>>> future;
 @override void initState(){super.initState();future=load();}
 Future<List<Map<String,dynamic>>> load()async{final r=await db.from('announcements').select('title,body').eq('published',true).order('created_at',ascending:false);return List<Map<String,dynamic>>.from(r);}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('వార్తలు & ప్రకటనలు')),body:FutureBuilder<List<Map<String,dynamic>>>(future:future,builder:(context,s){
  if(s.connectionState!=ConnectionState.done)return const Center(child:CircularProgressIndicator());
  if(s.hasError)return const Center(child:Text('వార్తలు లోడ్ కాలేదు.'));
  final rows=s.data??[];if(rows.isEmpty)return const Center(child:Text('ప్రస్తుతం ప్రకటనలు లేవు.'));
  return ListView.builder(padding:const EdgeInsets.all(14),itemCount:rows.length,itemBuilder:(context,i)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(rows[i]['title']??'',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),const SizedBox(height:8),Text(rows[i]['body']??'')]))));
 }));}
class HelpPage extends StatelessWidget{const HelpPage({super.key});@override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('సహాయం')),body:Center(child:Padding(padding:const EdgeInsets.all(22),child:Column(mainAxisSize:MainAxisSize.min,children:[
 const Icon(Icons.handshake_outlined,size:56,color:saffron),const SizedBox(height:14),const Text('మీ సమస్యను మాకు తెలియజేయండి',textAlign:TextAlign.center,style:TextStyle(fontSize:21,fontWeight:FontWeight.bold)),
 const SizedBox(height:12),const Text('Login లేదా OTP అవసరం లేదు. పేరు, ఫోన్ నంబర్, ప్రాంతం, వీధి పేరు, సమస్య వివరాలు నమోదు చేస్తే సరిపోతుంది.',textAlign:TextAlign.center),const SizedBox(height:20),
 FilledButton.icon(onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const ComplaintPage())),icon:const Icon(Icons.edit_note),label:const Text('ఫిర్యాదు నమోదు చేయండి'),style:FilledButton.styleFrom(backgroundColor:saffron))]))));}