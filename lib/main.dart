import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'more.dart';

const dark = Color(0xFF00695C);
const teal = Color(0xFF009688);
const light = Color(0xFF4DB6AC);
const bg = Color(0xFFF3FAF8);
const grad = LinearGradient(
  colors: [dark, teal, light],
  begin: Alignment.topRight,
  end: Alignment.bottomLeft,
);

const cities = [
  'أزرو', 'أزمور', 'أزيلال', 'أصيلة', 'أكادير', 'أكنول', 'أولاد تايمة',
  'آسفي', 'آيت ملول', 'إفران', 'إمزورن', 'إنزكان', 'إيمنتانوت',
  'ابن أحمد', 'ابن جرير', 'البروج', 'الجديدة', 'الحاجب', 'الحسيمة',
  'الخميسات', 'الداخلة', 'الدار البيضاء', 'الدروة', 'الراشيدية', 'الرباط',
  'الرشادية', 'الرماني', 'الريصاني', 'الزمامرة', 'السمارة', 'الصخيرات',
  'الصويرة', 'العرائش', 'العروي', 'العطاوية', 'العيون', 'العيون الشرقية',
  'الفقيه بن صالح', 'الفنيدق', 'القصر الكبير', 'القنيطرة', 'المحمدية',
  'المضيق', 'المنزل', 'الناظور', 'النواصر', 'اليوسفية', 'برشيد', 'بركان',
  'بنسليمان', 'بني أنصار', 'بني ملال', 'بوجدور', 'بوجنيبة', 'بوزنيقة',
  'بوعرفة', 'بومالن دادس', 'بويزكارن', 'بيوكرى', 'تارجيست', 'تارودانت',
  'تازة', 'تازناخت', 'تافراوت', 'تاهلة', 'تاوريرت', 'تاونات', 'تطوان',
  'تمارة', 'تنجداد', 'تنغير', 'تيزنيت', 'تيفلت', 'تيط مليل', 'تينغير',
  'جرادة', 'جرسيف', 'جرف الملحة', 'خريبكة', 'خنيفرة', 'دمنات', 'زاكورة',
  'زايو', 'زرهون', 'سبت الكردان', 'سبت جزولة', 'سطات', 'سلا', 'سوق السبت',
  'سيدي إفني', 'سيدي بنور', 'سيدي سليمان', 'سيدي قاسم', 'سيدي يحيى الغرب',
  'شفشاون', 'شيشاوة', 'صفرو', 'طاطا', 'طانطان', 'طرفاية', 'طنجة', 'فاس',
  'فجيج', 'قصبة تادلة', 'قلعة السراغنة', 'قلعة مكونة', 'كرسيف', 'كلميم',
  'مارتيل', 'مراكش', 'مرتيل', 'مريرت', 'مشرع بلقصيري', 'مكناس', 'ميدلت',
  'ميسور', 'واد زم', 'واد لاو', 'وادي أمليل', 'ورزازات', 'وزان', 'وجدة',
];

String norm(String s) => s.trim().replaceAll(RegExp('[أإآ]'), 'ا');
String canon(String s) => cities.firstWhere((c) => norm(c) == norm(s),
    orElse: () => s.trim());

final trips = FirebaseFirestore.instance.collection('trips');
String get myId => FirebaseAuth.instance.currentUser!.uid;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyCqRJXKDZ0d3LZKk3Q56EcVtW5C1YLGBuo',
      appId: '1:213664623685:android:5a11214bb8a12d26f8c72c',
      messagingSenderId: '213664623685',
      projectId: 'netqasmo',
    ),
  );
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Netqasmo',
      theme: ThemeData(
        colorScheme:
            ColorScheme.fromSeed(seedColor: teal).copyWith(primary: dark),
        scaffoldBackgroundColor: bg,
      ),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snap) =>
            snap.data == null ? const Login() : const Gate(),
      ),
    );
  }
}

InputDecoration field(String label, IconData icon) => InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: teal),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );

Widget box(Widget child) => Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Material(color: Colors.transparent, child: child),
    );

Widget gradButton(String text, VoidCallback onTap) => Container(
      height: 54,
      decoration: BoxDecoration(
        gradient: grad,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextButton(
        onPressed: onTap,
        child: Center(
          child: Text(text,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
        ),
      ),
    );

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final email = TextEditingController();
  final pass = TextEditingController();
  String error = '';

  Future<void> submit(bool isNew) async {
    final auth = FirebaseAuth.instance;
    try {
      if (isNew) {
        await auth.createUserWithEmailAndPassword(
            email: email.text.trim(), password: pass.text);
      } else {
        await auth.signInWithEmailAndPassword(
            email: email.text.trim(), password: pass.text);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => error = e.message ?? e.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            height: 280,
            decoration: const BoxDecoration(
              gradient: grad,
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(48)),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.directions_car, size: 60, color: teal),
                ),
                SizedBox(height: 12),
                Text('نتقاسمو',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.bold)),
                Text('نتقاسمو الطريق',
                    style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: field('الإيميل', Icons.email),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: pass,
                obscureText: true,
                decoration: field('كلمة السر', Icons.lock),
              ),
              const SizedBox(height: 24),
              gradButton('دخول', () => submit(false)),
              TextButton(
                  onPressed: () => submit(true),
                  child: const Text('صايب حساب جديد')),
              Text(error, style: const TextStyle(color: Colors.red)),
            ]),
          ),
        ],
      ),
    );
  }
}

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          foregroundColor: Colors.white,
          flexibleSpace: Container(
              decoration: const BoxDecoration(gradient: grad)),
          title: const Text('نتقاسمو',
              style: TextStyle(fontWeight: FontWeight.bold)),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => FirebaseAuth.instance.signOut(),
            ),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.search), text: 'قلب'),
              Tab(icon: Icon(Icons.add_circle), text: 'زيد رحلة'),
              Tab(icon: Icon(Icons.directions_car), text: 'رحلاتي'),
            ],
          ),
        ),
        body: TabBarView(children: [
          const Search(),
          const AddTrip(),
          TripList(trips.where('uid', isEqualTo: myId)),
        ]),
      ),
    );
  }
}

Widget cityBox(String label, String? value, ValueChanged<String?> onChanged) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Autocomplete<String>(
      initialValue: TextEditingValue(text: value ?? ''),
      optionsBuilder: (v) =>
          cities.where((c) => norm(c).contains(norm(v.text))),
      onSelected: onChanged,
      fieldViewBuilder: (context, controller, focus, submit) => TextField(
        controller: controller,
        focusNode: focus,
        decoration: field(label, Icons.location_on),
        onChanged: (t) => onChanged(t.trim().isEmpty ? null : canon(t)),
      ),
    ),
  );
}
class Search extends StatefulWidget {
  const Search({super.key});

  @override
  State<Search> createState() => _SearchState();
}

class _SearchState extends State<Search> {
  String? city;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        cityBox('فين بغيتي تمشي؟', city, (v) => setState(() => city = v)),
        Expanded(
          child: city == null
              ? const Center(
                  child: Icon(Icons.map, size: 100, color: light))
              : TripList(
                  trips.where('cities', arrayContains: city),
                  key: ValueKey(city),
                ),
        ),
      ]),
    );
  }
}

class TripList extends StatelessWidget {
  const TripList(this.query, {super.key});
  final Query<Map<String, dynamic>> query;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: query.snapshots(),
      builder: (context, snap) {
        if (snap.hasError) {
          return Center(child: Text('وقع مشكل: ${snap.error}'));
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final limit = DateTime.now().subtract(const Duration(hours: 2));
        final docs = snap.data!.docs
            .where((d) => (d['date'] as Timestamp).toDate().isAfter(limit))
            .toList()
          ..sort((a, b) =>
              (a['date'] as Timestamp).compareTo(b['date'] as Timestamp));
        if (docs.isEmpty) {
          return const Center(child: Text('ما كاين حتى رحلة دابا'));
        }
        return ListView(
          padding: const EdgeInsets.all(8),
          children: [for (final d in docs) tripCard(d)],
        );
      },
    );
  }

  Widget tripCard(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final t = (d['date'] as Timestamp).toDate();
    final stops = List<String>.from(d['stops']);
    final minute = t.minute.toString().padLeft(2, '0');
    return box(Column(children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          gradient: grad,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Row(children: [
          const Icon(Icons.directions_car, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(
            child: Text('من ${d['from']} إلى ${d['to']}',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
          ),
        ]),
      ),
      ListTile(
        subtitle: SelectableText(
          '📅 ${t.day}/${t.month}/${t.year}   🕒 ${t.hour}:$minute\n'
          '${stops.isEmpty ? '' : '📍 كيدوز من: ${stops.join('، ')}\n'}'
          '💺 البلايص: ${d['seats']}\n📞 ${d['phone']}',
          style: const TextStyle(fontSize: 15, height: 1.8),
        ),
        trailing: d['uid'] == myId
            ? IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () => d.reference.delete(),
              )
            : null,
      ),
    ]));
  }
}

class AddTrip extends StatefulWidget {
  const AddTrip({super.key});

  @override
  State<AddTrip> createState() => _AddTripState();
}

class _AddTripState extends State<AddTrip> {
  String? from, to;
  final stops = <String>{};
  DateTime? day;
  TimeOfDay? time;
  int seats = 3;
  final phone = TextEditingController();

  void say(String text) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(text)));

  Future<void> save() async {
    if (from == null ||
        to == null ||
        from == to ||
        day == null ||
        time == null ||
        phone.text.trim().isEmpty) {
      say('عمر كاع الخانات');
      return;
    }
    final date = DateTime(
        day!.year, day!.month, day!.day, time!.hour, time!.minute);
    if (date.isBefore(DateTime.now())) {
      say('هاد الوقت فات');
      return;
    }
    final way = stops.where((c) => c != from && c != to).toList();
    try {
      await trips.add({
        'uid': myId,
        'from': from,
        'to': to,
        'stops': way,
        'cities': [...way, to],
        'date': Timestamp.fromDate(date),
        'seats': seats,
        'phone': phone.text.trim(),
      });
      if (mounted) say('تزادت الرحلة ✅');
    } on FirebaseException catch (e) {
      if (mounted) say(e.message ?? e.code);
    }
  }

  Future<void> pickDay() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (mounted && picked != null) setState(() => day = picked);
  }

  Future<void> pickTime() async {
    final picked = await showTimePicker(
        context: context, initialTime: TimeOfDay.now());
    if (mounted && picked != null) setState(() => time = picked);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      cityBox('منين غادي', from, (v) => setState(() => from = v)),
      cityBox('فين غادي', to, (v) => setState(() => to = v)),
      box(ExpansionTile(
        shape: const Border(),
        leading: const Icon(Icons.route, color: teal),
        title: Text('المدن اللي فالطريق (${stops.length})'),
        children: [
          Wrap(spacing: 8, children: [
            for (final c in cities)
              FilterChip(
                label: Text(c),
                selected: stops.contains(c),
                onSelected: (on) =>
                    setState(() => on ? stops.add(c) : stops.remove(c)),
              ),
          ]),
        ],
      )),
      box(ListTile(
        leading: const Icon(Icons.calendar_today, color: teal),
        title: Text(day == null
            ? 'اختار النهار'
            : '${day!.day}/${day!.month}/${day!.year}'),
        onTap: pickDay,
      )),
      box(ListTile(
        leading: const Icon(Icons.access_time, color: teal),
        title: Text(time == null ? 'اختار الوقت' : time!.format(context)),
        onTap: pickTime,
      )),
      box(ListTile(
        leading: const Icon(Icons.event_seat, color: teal),
        title: Text('البلايص: $seats'),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
            icon: const Icon(Icons.remove_circle),
            onPressed: seats > 1 ? () => setState(() => seats--) : null,
          ),
          IconButton(
            icon: const Icon(Icons.add_circle),
            onPressed: seats < 7 ? () => setState(() => seats++) : null,
          ),
        ]),
      )),
      TextField(
        controller: phone,
        keyboardType: TextInputType.phone,
        decoration: field('النمرة ديالك', Icons.phone),
      ),
      const SizedBox(height: 16),
      gradButton('نشر الرحلة', save),
    ]);
  }
}
