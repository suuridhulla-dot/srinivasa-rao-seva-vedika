
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const saffron = Color(0xFFB65312);
const saffronDark = Color(0xFF84380B);
const gold = Color(0xFFD7A63A);
const ink = Color(0xFF25211D);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://zhdqnsoymoubmkywmcnx.supabase.co',
  );
  const anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable__uOncZfI9VKf0CJo9QFsRw__fBBFkTe',
  );
  if (url.isNotEmpty && anonKey.isNotEmpty) {
    await Supabase.initialize(url: url, anonKey: anonKey);
  }
  runApp(const SevaVedikaApp());
}

bool get backendReady {
  const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://zhdqnsoymoubmkywmcnx.supabase.co',
  );
  const key = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable__uOncZfI9VKf0CJo9QFsRw__fBBFkTe',
  );
  return url.isNotEmpty && key.isNotEmpty;
}

SupabaseClient? get db => backendReady ? Supabase.instance.client : null;

class SevaVedikaApp extends StatelessWidget {
  const SevaVedikaApp({super.key});
  @override
  Widget build(BuildContext context) {
    final base = ThemeData(useMaterial3: true, colorSchemeSeed: saffron);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'శ్రీనివాసరావు సేవా వేదిక',
      theme: base.copyWith(
        scaffoldBackgroundColor: const Color(0xFFFFFBF6),
        textTheme: GoogleFonts.notoSansTeluguTextTheme(base.textTheme),
        appBarTheme: const AppBarTheme(backgroundColor: saffron, foregroundColor: Colors.white),
        inputDecorationTheme: InputDecorationTheme(
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    if (!backendReady) return const SetupRequiredPage();
    return StreamBuilder<AuthState>(
      stream: db!.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (db!.auth.currentSession == null) return const LoginPage();
        return const HomeShell();
      },
    );
  }
}

class SetupRequiredPage extends StatelessWidget {
  const SetupRequiredPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: const [
        Icon(Icons.cloud_off, color: saffron, size: 54),
        SizedBox(height: 14),
        Text('Backend సెటప్ అవసరం', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        Text('Supabase Project URL మరియు Anon Key జోడించిన తర్వాత OTP Login పనిచేస్తుంది.', textAlign: TextAlign.center),
      ]),
    )),
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  final phone = TextEditingController();
  final otp = TextEditingController();
  bool sent = false, busy = false;
  String error = '';
  @override
  void dispose() { phone.dispose(); otp.dispose(); super.dispose(); }

  String get e164 {
    final p = phone.text.trim().replaceAll(RegExp(r'[^0-9+]'), '');
    return p.startsWith('+') ? p : '+91$p';
  }

  Future<void> sendOtp() async {
    if (phone.text.trim().replaceAll(RegExp(r'\D'), '').length != 10) {
      setState(() => error = '10 అంకెల మొబైల్ నంబర్ నమోదు చేయండి.'); return;
    }
    setState(() { busy = true; error = ''; });
    try {
      await db!.auth.signInWithOtp(phone: e164);
      setState(() => sent = true);
    } catch (e) {
      final message = e.toString();
      setState(() => error = message.contains('Failed host lookup') || message.contains('SocketException')
          ? 'సర్వర్‌కు కనెక్షన్ రావడం లేదు. ఇంటర్నెట్ కనెక్షన్ మార్చి మళ్లీ ప్రయత్నించండి.'
          : 'OTP పంపలేకపోయాం: $e');
    }
    finally { if (mounted) setState(() => busy = false); }
  }

  Future<void> verify() async {
    if (otp.text.trim().length < 4) { setState(() => error = 'OTP నమోదు చేయండి.'); return; }
    setState(() { busy = true; error = ''; });
    try {
      await db!.auth.verifyOTP(phone: e164, token: otp.text.trim(), type: OtpType.sms);
      if (mounted) Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ProfileSetupPage()));
    } catch (e) { setState(() => error = 'OTP సరిపోలలేదు: $e'); }
    finally { if (mounted) setState(() => busy = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
          colors: [Color(0xFFFFF0DF), Color(0xFFFFFBF6), Colors.white],
        ),
      ),
      child: SafeArea(child: Center(child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [saffron, saffronDark]),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [BoxShadow(color: saffron.withOpacity(.22), blurRadius: 22, offset: const Offset(0, 10))],
            ),
            child: Column(children: [
              const CircleAvatar(radius: 42, backgroundColor: Colors.white, child: Icon(Icons.volunteer_activism, color: saffron, size: 42)),
              const SizedBox(height: 16),
              const Text('శ్రీనివాసరావు సేవా వేదిక', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: Colors.white)),
              const SizedBox(height: 7),
              const Text('ప్రజల కోసం… ప్రజలతో కలిసి…', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.white70)),
            ]),
          ),
          const SizedBox(height: 28),
          const Text('స్వాగతం', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold, color: saffronDark)),
          const SizedBox(height: 6),
          const Text('మీ మొబైల్ నంబర్‌తో సురక్షితంగా ప్రవేశించండి',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFF0DDC8)),
              boxShadow: [BoxShadow(color: Colors.brown.withOpacity(.06), blurRadius: 18, offset: const Offset(0, 6))]),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              TextField(controller: phone, keyboardType: TextInputType.phone, maxLength: 10,
                decoration: const InputDecoration(labelText: 'మొబైల్ నంబర్', prefixText: '+91 ', counterText: '',
                  prefixIcon: Icon(Icons.phone_android, color: saffron))),
              if (sent) ...[
                const SizedBox(height: 14),
                TextField(controller: otp, keyboardType: TextInputType.number, maxLength: 6,
                  decoration: const InputDecoration(labelText: 'OTP నమోదు చేయండి', prefixIcon: Icon(Icons.lock_outline, color: saffron))),
              ],
              if (error.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 10),
                child: Text(error, style: const TextStyle(color: Colors.red))),
              const SizedBox(height: 18),
              SizedBox(height: 54, child: FilledButton(
                onPressed: busy ? null : (sent ? verify : sendOtp),
                style: FilledButton.styleFrom(backgroundColor: saffron, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                child: Text(busy ? 'దయచేసి వేచి ఉండండి…' : (sent ? 'OTP ధృవీకరించండి' : 'OTP పంపండి'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              )),
              if (sent) Center(child: TextButton(onPressed: busy ? null : sendOtp, child: const Text('మళ్లీ OTP పంపండి'))),
            ]),
          ),
          const SizedBox(height: 18),
          const Text('మీ వివరాలు సురక్షితంగా ఉంటాయి', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.black45)),
        ]),
      ))),
    ),
  );
}

class ProfileSetupPage extends StatefulWidget {
  const ProfileSetupPage({super.key});
  @override
  State<ProfileSetupPage> createState() => _ProfileSetupPageState();
}
class _ProfileSetupPageState extends State<ProfileSetupPage> {
  final name = TextEditingController(), village = TextEditingController();
  bool busy = false;
  @override
  void dispose() { name.dispose(); village.dispose(); super.dispose(); }
  Future<void> save() async {
    if (name.text.trim().isEmpty || village.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('పేరు, గ్రామం నమోదు చేయండి.'))); return;
    }
    setState(() => busy = true);
    try {
      final user = db!.auth.currentUser!;
      await db!.from('profiles').upsert({
        'id': user.id, 'phone': user.phone, 'full_name': name.text.trim(),
        'village': village.text.trim(), 'role': 'member'
      });
      if (mounted) Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomeShell()), (_) => false);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ప్రొఫైల్ సేవ్ కాలేదు: $e')));
    } finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('మీ ప్రొఫైల్')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('సభ్యుల వివరాలు', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      const SizedBox(height: 18),
      TextField(controller: name, decoration: const InputDecoration(labelText: 'పూర్తి పేరు')),
      const SizedBox(height: 14),
      TextField(controller: village, decoration: const InputDecoration(labelText: 'గ్రామం / పట్టణం')),
      const SizedBox(height: 22),
      FilledButton(onPressed: busy ? null : save, style: FilledButton.styleFrom(backgroundColor: saffron), child: Text(busy ? 'సేవ్ అవుతోంది…' : 'ప్రొఫైల్ సేవ్ చేయండి')),
    ]),
  );
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}
class _HomeShellState extends State<HomeShell> {
  int selected = 0;
  final pages = const [HomePage(), ServicesPage(), HelpPage(), BookPage(), ProfilePage()];
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: IndexedStack(index: selected, children: pages)),
    bottomNavigationBar: NavigationBar(
      selectedIndex: selected, onDestinationSelected: (v) => setState(() => selected = v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'హోమ్'),
        NavigationDestination(icon: Icon(Icons.volunteer_activism_outlined), label: 'సేవలు'),
        NavigationDestination(icon: Icon(Icons.handshake_outlined), label: 'సహాయం'),
        NavigationDestination(icon: Icon(Icons.menu_book_outlined), label: 'గ్రంథం'),
        NavigationDestination(icon: Icon(Icons.person_outline), label: 'ప్రొఫైల్'),
      ],
    ),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      SliverToBoxAdapter(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF762B08), Color(0xFFB65312), Color(0xFFE18A27)],
            ),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 54, height: 54,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)),
                child: const Icon(Icons.volunteer_activism, color: saffronDark, size: 32),
              ),
              const SizedBox(width: 12),
              const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('శ్రీనివాసరావు', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 19)),
                Text('సేవా వేదిక', style: TextStyle(color: Color(0xFFFFE2BD), fontSize: 14, fontWeight: FontWeight.w600)),
              ])),
              IconButton(
                onPressed: () => _msg(context, 'కొత్త నోటిఫికేషన్లు లేవు.'),
                icon: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 28),
              ),
            ]),
            const SizedBox(height: 26),
            const Text('ప్రజల కోసం…', style: TextStyle(color: Colors.white, fontSize: 29, fontWeight: FontWeight.w900)),
            const Text('ప్రజలతో కలిసి…', style: TextStyle(color: Color(0xFFFFE5C2), fontSize: 23, fontWeight: FontWeight.w800)),
            const SizedBox(height: 9),
            const Text('సేవే మన లక్ష్యం  •  సమాజమే మన కుటుంబం', style: TextStyle(color: Colors.white, fontSize: 13)),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpRequestPage())),
              icon: const Icon(Icons.add_circle_outline),
              label: const Text('సహాయం / సమస్య నమోదు చేయండి'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFFFE9CF), foregroundColor: saffronDark,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            )),
          ]),
        ),
      ),
      const SliverToBoxAdapter(child: Padding(
        padding: EdgeInsets.fromLTRB(18, 23, 18, 13),
        child: Text('ముఖ్యమైన విభాగాలు', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: ink)),
      )),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 26),
        sliver: SliverGrid.count(
          crossAxisCount: 2, mainAxisSpacing: 13, crossAxisSpacing: 13, childAspectRatio: 1.08,
          children: [
            Tile(icon: Icons.campaign_rounded, title: 'తాజా వార్తలు', sub: 'ప్రకటనలు & సమాచారం', tap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AnnouncementsPage()))),
            Tile(icon: Icons.volunteer_activism_rounded, title: 'సేవా కార్యక్రమాలు', sub: 'ప్రజా సేవా వివరాలు', tap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ServicesPage()))),
            Tile(icon: Icons.assignment_outlined, title: 'సహాయ అభ్యర్థన', sub: 'మీ అవసరాన్ని తెలియజేయండి', tap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpRequestPage()))),
            Tile(icon: Icons.track_changes_rounded, title: 'అభ్యర్థన స్థితి', sub: 'మీ దరఖాస్తు వివరాలు', tap: () => _msg(context, 'ట్రాకింగ్ విభాగం తదుపరి దశలో జోడిస్తాము.')),
            Tile(icon: Icons.photo_library_outlined, title: 'ఫోటో గ్యాలరీ', sub: 'కార్యక్రమాల చిత్రాలు', tap: () => _msg(context, 'ఫోటో గ్యాలరీ త్వరలో అందుబాటులోకి వస్తుంది.')),
            Tile(icon: Icons.play_circle_outline_rounded, title: 'వీడియోలు', sub: 'కార్యక్రమాల వీడియోలు', tap: () => _msg(context, 'వీడియోల విభాగం త్వరలో అందుబాటులోకి వస్తుంది.')),
            Tile(icon: Icons.menu_book_rounded, title: 'అభినందన గ్రంథం', sub: 'డిజిటల్ పుస్తకం', tap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookPage()))),
            Tile(icon: Icons.groups_rounded, title: 'రామసేన సభ్యత్వం', sub: 'సభ్యుల వివరాలు', tap: () => _msg(context, 'సభ్యత్వ నమోదు తదుపరి దశలో జోడిస్తాము.')),
          ],
        ),
      ),
    ],
  );
}

class AnnouncementsPage extends StatefulWidget {
  const AnnouncementsPage({super.key});
  @override
  State<AnnouncementsPage> createState() => _AnnouncementsPageState();
}
class _AnnouncementsPageState extends State<AnnouncementsPage> {
  List<dynamic> items = [];
  bool loading = true;
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    try {
      items = await db!.from('announcements').select().eq('published', true).order('created_at', ascending: false);
    } catch (_) {}
    if (mounted) setState(() => loading = false);
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('తాజా వార్తలు & ప్రకటనలు')),
    body: loading ? const Center(child: CircularProgressIndicator())
      : items.isEmpty ? const Center(child: Text('ప్రస్తుతం ప్రకటనలు లేవు.'))
      : RefreshIndicator(onRefresh: load, child: ListView.builder(
        padding: const EdgeInsets.all(14), itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return Card(margin: const EdgeInsets.only(bottom: 12), child: Padding(
            padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [const Icon(Icons.campaign, color: saffron), const SizedBox(width: 8), Expanded(child: Text(item['title'] ?? '', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)))]),
              const SizedBox(height: 10), Text(item['body'] ?? '', style: const TextStyle(height: 1.6)),
            ]),
          ));
        },
      )),
  );
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}
class _ProfilePageState extends State<ProfilePage> {
  Map<String, dynamic>? profile;
  bool loading = true;
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    try {
      final u = db!.auth.currentUser!;
      final row = await db!.from('profiles').select().eq('id', u.id).maybeSingle();
      if (mounted) setState(() { profile = row; loading = false; });
    } catch (_) { if (mounted) setState(() => loading = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('నా ప్రొఫైల్'), actions: [IconButton(onPressed: () async { await db!.auth.signOut(); }, icon: const Icon(Icons.logout))]),
    body: loading ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.all(20), children: [
      const CircleAvatar(radius: 42, backgroundColor: Color(0xFFFFE9D8), child: Icon(Icons.person, color: saffron, size: 46)),
      const SizedBox(height: 14),
      Text(profile?['full_name'] ?? 'పేరు నమోదు కాలేదు', textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      Text(profile?['phone'] ?? '', textAlign: TextAlign.center),
      const SizedBox(height: 22),
      Card(child: ListTile(leading: const Icon(Icons.location_on, color: saffron), title: const Text('గ్రామం / పట్టణం'), subtitle: Text(profile?['village'] ?? 'వివరాలు లేవు'))),
      Card(child: ListTile(leading: const Icon(Icons.verified_user, color: saffron), title: const Text('సభ్యత్వం'), subtitle: Text(profile?['role'] ?? 'member'))),
      if (profile?['role'] == 'admin') FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPage())), icon: const Icon(Icons.admin_panel_settings), label: const Text('Admin Panel'), style: FilledButton.styleFrom(backgroundColor: saffron)),
    ]),
  );
}

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});
  @override
  State<AdminPage> createState() => _AdminPageState();
}
class _AdminPageState extends State<AdminPage> {
  List<dynamic> requests = [];
  bool loading = true;
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    try { requests = await db!.from('help_requests').select().order('created_at', ascending: false); }
    catch (_) {}
    if (mounted) setState(() => loading = false);
  }
  Future<void> update(String id, String status) async {
    await db!.from('help_requests').update({'status': status}).eq('id', id);
    await load();
  }
  Future<void> addAnnouncement() async {
    final title = TextEditingController();
    final body = TextEditingController();
    final saved = await showDialog<bool>(context: context, builder: (context) => AlertDialog(
      title: const Text('కొత్త ప్రకటన'),
      content: SizedBox(width: 420, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: title, decoration: const InputDecoration(labelText: 'శీర్షిక')),
        const SizedBox(height: 10),
        TextField(controller: body, minLines: 3, maxLines: 5, decoration: const InputDecoration(labelText: 'వివరాలు')),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('రద్దు')),
        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('ప్రచురించు')),
      ],
    ));
    if (saved == true && title.text.trim().isNotEmpty && body.text.trim().isNotEmpty) {
      try {
        await db!.from('announcements').insert({
          'title': title.text.trim(), 'body': body.text.trim(),
          'created_by': db!.auth.currentUser!.id, 'published': true,
        });
        if (mounted) _msg(context, 'ప్రకటన ప్రచురించబడింది.');
      } catch (e) { if (mounted) _msg(context, 'ప్రచురించలేకపోయాం: $e'); }
    }
    title.dispose(); body.dispose();
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Admin Panel')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: addAnnouncement, backgroundColor: saffron,
      icon: const Icon(Icons.add), label: const Text('ప్రకటన జోడించండి'),
    ),
    body: loading ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.all(14), children: [
      const Text('సహాయ అభ్యర్థనల నిర్వహణ', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      if (requests.isEmpty) const Padding(padding: EdgeInsets.all(20), child: Text('ప్రస్తుతం అభ్యర్థనలు లేవు.')),
      ...requests.map((r) => Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${r['category'] ?? 'సహాయం'} · ${r['status'] ?? 'pending'}', style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(r['details'] ?? ''),
        Text('పేరు: ${r['full_name'] ?? ''}  |  ఫోన్: ${r['phone'] ?? ''}'),
        Wrap(spacing: 8, children: [
          TextButton(onPressed: () => update(r['id'].toString(), 'reviewing'), child: const Text('పరిశీలనలో')),
          TextButton(onPressed: () => update(r['id'].toString(), 'resolved'), child: const Text('పరిష్కరించబడింది')),
        ]),
      ])))),
    ]),
  );
}

class ServicesPage extends StatelessWidget {
  const ServicesPage({super.key});
  @override
  Widget build(BuildContext context) => const InfoPage(title: 'సేవా కార్యక్రమాలు', icon: Icons.volunteer_activism, body: 'శ్రీనివాసరావు గారు చేసిన సేవా కార్యక్రమాల ఫోటోలు, తేదీలు, ప్రదేశాలు, ధృవీకరించిన వివరాలు ఇక్కడ ప్రచురించబడతాయి.');
}
class BookPage extends StatelessWidget {
  const BookPage({super.key});
  @override
  Widget build(BuildContext context) => const InfoPage(title: 'అభినందన గ్రంథం', icon: Icons.menu_book, body: 'అభినందన గ్రంథం PDF జోడించిన తర్వాత ఇక్కడ చదవலாம்.');
}
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(20), children: [
    const Icon(Icons.handshake, size: 48, color: saffron),
    const Text('సహాయం కావాలి', textAlign: TextAlign.center, style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    const Text('వైద్యం, విద్య, ఉద్యోగం లేదా ఇతర అవసరాల కోసం సహాయ అభ్యర్థన పంపండి.', textAlign: TextAlign.center),
    const SizedBox(height: 18),
    FilledButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpRequestPage())), style: FilledButton.styleFrom(backgroundColor: saffron), child: const Text('అభ్యర్థన ఫారం తెరవండి')),
  ]);
}

class HelpRequestPage extends StatefulWidget {
  const HelpRequestPage({super.key});
  @override
  State<HelpRequestPage> createState() => _HelpRequestPageState();
}
class _HelpRequestPageState extends State<HelpRequestPage> {
  final name = TextEditingController(), phone = TextEditingController(), details = TextEditingController();
  String category = 'వైద్య సహాయం';
  bool busy = false;
  @override
  void dispose() { name.dispose(); phone.dispose(); details.dispose(); super.dispose(); }
  Future<void> submit() async {
    if (name.text.trim().isEmpty || !RegExp(r'^\d{10}$').hasMatch(phone.text.trim()) || details.text.trim().isEmpty) {
      _msg(context, 'పేరు, 10 అంకెల ఫోన్, వివరాలు సరిగా నమోదు చేయండి.'); return;
    }
    setState(() => busy = true);
    try {
      await db!.from('help_requests').insert({
        'user_id': db!.auth.currentUser!.id, 'full_name': name.text.trim(),
        'phone': phone.text.trim(), 'category': category, 'details': details.text.trim(),
      });
      if (mounted) { _msg(context, 'మీ అభ్యర్థన నమోదు అయింది.'); Navigator.pop(context); }
    } catch (e) { if (mounted) _msg(context, 'సమర్పించలేకపోయాం: $e'); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('సహాయ అభ్యర్థన')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      TextField(controller: name, decoration: const InputDecoration(labelText: 'పేరు')),
      const SizedBox(height: 12),
      TextField(controller: phone, keyboardType: TextInputType.phone, maxLength: 10, decoration: const InputDecoration(labelText: 'మొబైల్ నంబర్')),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(value: category, decoration: const InputDecoration(labelText: 'సహాయం రకం'), items: const ['వైద్య సహాయం','విద్యా సహాయం','ఉద్యోగ సహాయం','ఇతర సహాయం'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setState(() => category = v ?? category)),
      const SizedBox(height: 12),
      TextField(controller: details, minLines: 4, maxLines: 6, decoration: const InputDecoration(labelText: 'మీ అవసరాన్ని వివరించండి')),
      const SizedBox(height: 18),
      FilledButton(onPressed: busy ? null : submit, style: FilledButton.styleFrom(backgroundColor: saffron), child: Text(busy ? 'పంపుతోంది…' : 'అభ్యర్థన పంపండి')),
    ]),
  );
}

class PostsPage extends StatelessWidget {
  const PostsPage({super.key});
  @override
  Widget build(BuildContext context) => const InfoPage(title: 'ప్రజల పోస్టులు', icon: Icons.forum, body: 'ప్రజల పోస్టుల ప్రచురణ, moderation తదుపరి దశలో జోడిస్తాము.');
}
class InfoPage extends StatelessWidget {
  final String title, body; final IconData icon;
  const InfoPage({super.key, required this.title, required this.body, required this.icon});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(22), children: [
    const SizedBox(height: 18), Icon(icon, color: saffron, size: 48), const SizedBox(height: 18),
    Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: ink)),
    const SizedBox(height: 12), Text(body, style: const TextStyle(height: 1.8)), const SizedBox(height: 20),
    const Text('ధృవీకరించిన సమాచారం త్వరలో జోడించబడుతుంది.', style: TextStyle(color: Colors.black54)),
  ]);
}
class Tile extends StatelessWidget {
  final IconData icon; final String title, sub; final VoidCallback tap;
  const Tile({super.key, required this.icon, required this.title, required this.sub, required this.tap});
  @override
  Widget build(BuildContext context) => Card(child: InkWell(borderRadius: BorderRadius.circular(18), onTap: tap, child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
    Icon(icon, color: saffron, size: 30), const SizedBox(height: 10),
    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: ink)),
    Text(sub, style: const TextStyle(fontSize: 11, color: Colors.black54)),
  ]))));
}
void _msg(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
