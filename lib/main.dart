import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';

const teal = Color(0xFF00796B), sun = Color(0xFFFFA726);
const grad = LinearGradient(colors: [Color(0xFF004D40), teal, sun],
    begin: Alignment.topRight, end: Alignment.bottomLeft);

String country = '', city = '';
double lat = 0, lng = 0;
int lang = 2; // 0 ar, 1 fr, 2 en

const words = {
  'app': ['مجموعين', 'Majmou3in', 'Majmou3in'],
  'slogan': ['كلشي فبلاصة وحدة، ومجموعين', 'Tout, ensemble', 'Everything, together'],
  'ride': ['نتقاسمو الطريق', 'Covoiturage', 'Share the road'],
  'event': ['حفلات ورحلات', 'Fêtes et voyages', 'Events and trips'],
  'clean': ['المناج', 'Ménage', 'Cleaning'],
  'wash': ['لفاج متنقل', 'Lavage mobile', 'Mobile car wash'],
  'barber': ['الحلاقة', 'Coiffure', 'Barbers'],
  'craft': ['الحرف', 'Artisans', 'Trades'],
  'job': ['كنقلب على خدمة', 'Je cherche un emploi', 'Job seekers'],
  'about': ['غادي لشي مدينة؟ نشر طريقك وقسم المقعد. بغيتي تمشي؟ شوف شكون غادي من مدينتك وتواصل معاه.',
    'Publiez votre trajet ou trouvez un conducteur de votre ville.',
    'Post your trip or find a driver from your city.'],
  'add': ['زيد إعلان', 'Publier', 'Post'],
  'name': ['الإسم الكامل', 'Nom complet', 'Full name'],
  'phone': ['رقم الهاتف', 'Téléphone', 'Phone'],
  'insta': ['إنستغرام (اختياري)', 'Instagram (facultatif)', 'Instagram (optional)'],
  'city': ['المدينة', 'Ville', 'City'],
  'to': ['الوجهة', 'Destination', 'Destination'],
  'desc': ['الوصف والشرح', 'Description', 'Description'],
  'date': ['التاريخ', 'Date', 'Date'],
  'photo': ['الصورة', 'Photo', 'Photo'],
  'diploma': ['صورة الدبلوم', 'Diplôme', 'Diploma'],
  'save': ['نشر', 'Publier', 'Publish'],
  'fill': ['عمر كاع المعلومات', 'Remplissez tout', 'Fill in everything'],
  'empty': ['ما كاين والو دابا', 'Rien pour le moment', 'Nothing yet'],
  'review': ['رأيك', 'Votre avis', 'Your review'],
  'login': ['دخول', 'Connexion', 'Sign in'],
  'new': ['حساب جديد', 'Créer un compte', 'New account'],
  'pass': ['كلمة السر', 'Mot de passe', 'Password'],
};
String t(String k) => words[k]![lang];
String get me => FirebaseAuth.instance.currentUser!.uid;
final posts = FirebaseFirestore.instance.collection('posts');

Future<void> locate() async {
  var p = await Geolocator.checkPermission();
  if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
  final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.low));
  lat = (pos.latitude * 100).round() / 100;
  lng = (pos.longitude * 100).round() / 100;
  final place = (await placemarkFromCoordinates(lat, lng)).first;
  country = place.isoCountryCode ?? '';
  city = place.locality ?? '';
  const ar = 'MA DZ TN LY MR EG SD JO LB SY IQ SA AE QA KW BH OM YE PS';
  const fr = 'FR BE SN CI ML BF NE TG BJ CM GA CG CD GN TD MG HT';
  lang = ar.contains(country) ? 0 : fr.contains(country) ? 1 : 2;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: const FirebaseOptions(
    apiKey: 'AIzaSyCqRJXKDZ0d3LZKk3Q56EcVtW5C1YLGBuo',
    appId: '1:213664623685:android:5a11214bb8a12d26f8c72c',
    messagingSenderId: '213664623685',
    projectId: 'netqasmo',
  ));
  runApp(const App());
}

class App extends StatefulWidget {
  const App({super.key});
  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  Future<void> ready = locate();
  @override
  Widget build(BuildContext context) => FutureBuilder(
        future: ready,
        builder: (context, s) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: ThemeData(colorSchemeSeed: teal),
          builder: (context, child) => Directionality(
              textDirection: lang == 0 ? TextDirection.rtl : TextDirection.ltr,
              child: child!),
          home: s.hasError
              ? Scaffold(body: Center(child: FilledButton(
                  onPressed: () => setState(() => ready = locate()),
                  child: const Text('GPS ↻'))))
              : s.connectionState != ConnectionState.done
                  ? const Scaffold(body: Center(child: Logo()))
                  : StreamBuilder(
                      stream: FirebaseAuth.instance.authStateChanges(),
                      builder: (context, u) =>
                          u.data == null ? const Login() : const Home()),
        ),
      );
}

class Logo extends StatelessWidget {
  const Logo({super.key});
  @override
  Widget build(BuildContext context) =>
      Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(gradient: grad, shape: BoxShape.circle),
          child: const Icon(Icons.diversity_3, size: 70, color: Colors.white),
        ),
        const Text('مجموعين 🎉',
            style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: teal)),
      ]);
}

Widget input(String k, TextEditingController c, {int lines = 1}) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(controller: c, maxLines: lines,
          decoration: InputDecoration(
              labelText: t(k), border: const OutlineInputBorder())),
    );

void say(BuildContext c, String s) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(s)));
void open(BuildContext c, Widget w) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => w));

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final mail = TextEditingController(), pass = TextEditingController();
  Future<void> go(bool isNew) async {
    final a = FirebaseAuth.instance;
    try {
      isNew
          ? await a.createUserWithEmailAndPassword(
              email: mail.text.trim(), password: pass.text)
          : await a.signInWithEmailAndPassword(
              email: mail.text.trim(), password: pass.text);
    } on FirebaseAuthException catch (e) {
      if (mounted) say(context, e.message ?? e.code);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: ListView(padding: const EdgeInsets.all(24), children: [
          const SizedBox(height: 50),
          const Logo(),
          Text(t('slogan'), textAlign: TextAlign.center),
          const SizedBox(height: 24),
          TextField(controller: mail,
              decoration: const InputDecoration(labelText: 'Email')),
          TextField(controller: pass, obscureText: true,
              decoration: InputDecoration(labelText: t('pass'))),
          const SizedBox(height: 16),
          FilledButton(onPressed: () => go(false), child: Text(t('login'))),
          TextButton(onPressed: () => go(true), child: Text(t('new'))),
        ]),
      );
}

class Home extends StatelessWidget {
  const Home({super.key});
  @override
  Widget build(BuildContext context) {
    const items = {
      'ride': Icons.directions_car, 'event': Icons.celebration,
      'clean': Icons.cleaning_services, 'wash': Icons.local_car_wash,
      'barber': Icons.content_cut, 'craft': Icons.handyman, 'job': Icons.work,
    };
    return Scaffold(
      appBar: AppBar(title: Text('${t('app')} • $city'), actions: [
        IconButton(icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut()),
      ]),
      body: GridView.count(
        crossAxisCount: 2, padding: const EdgeInsets.all(12),
        mainAxisSpacing: 12, crossAxisSpacing: 12,
        children: [
          for (final e in items.entries)
            InkWell(
              onTap: () => open(context, Section(e.key)),
              child: Ink(
                decoration: BoxDecoration(
                    gradient: grad, borderRadius: BorderRadius.circular(28)),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(e.value, size: 52, color: Colors.white),
                      Text(t(e.key), textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.white, fontSize: 17)),
                    ]),
              ),
            ),
        ],
      ),
    );
  }
}

double km(Map m) =>
    Geolocator.distanceBetween(lat, lng, m['lat'], m['lng']) / 1000;

class Section extends StatefulWidget {
  const Section(this.kind, {super.key});
  final String kind;
  @override
  State<Section> createState() => _SectionState();
}

class _SectionState extends State<Section> {
  String search = '';
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(t(widget.kind))),
        floatingActionButton: FloatingActionButton.extended(
            onPressed: () => open(context, Add(widget.kind)),
            label: Text(t('add'))),
        body: Column(children: [
          if (widget.kind == 'ride')
            Padding(padding: const EdgeInsets.all(12), child: Text(t('about'))),
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: (v) => setState(() => search = v.trim().toLowerCase()),
              decoration: InputDecoration(
                  labelText: t(widget.kind == 'ride' ? 'to' : 'city'),
                  prefixIcon: const Icon(Icons.search)),
            ),
          ),
          Expanded(
            child: StreamBuilder(
              stream: posts.where('country', isEqualTo: country)
                  .where('kind', isEqualTo: widget.kind).snapshots(),
              builder: (context, s) {
                if (s.hasError) return Text('${s.error}');
                final key = widget.kind == 'ride' ? 'to' : 'city';
                final list = (s.data?.docs ?? []).where((d) {
                  final m = d.data();
                  final date = m['date'] as Timestamp?;
                  return '${m[key]}'.toLowerCase().contains(search) &&
                      (date == null || date.toDate().isAfter(DateTime.now()));
                }).toList()
                  ..sort((a, b) => km(a.data()).compareTo(km(b.data())));
                if (list.isEmpty) return Center(child: Text(t('empty')));
                return ListView(children: [
                  for (final d in list)
                    Card(child: ListTile(
                      leading: d['photo'] == ''
                          ? const CircleAvatar(child: Icon(Icons.person))
                          : CircleAvatar(backgroundImage:
                              MemoryImage(base64Decode(d['photo']))),
                      title: Text(d['name']),
                      subtitle: Text('${d['city']} ${d['to']}  •  ${km(d.data()).round()} km'),
                      onTap: () => open(context, Details(d.reference, d.data())),
                    )),
                ]);
              },
            ),
          ),
        ]),
      );
}

class Details extends StatelessWidget {
  Details(this.ref, this.m, {super.key});
  final DocumentReference ref;
  final Map<String, dynamic> m;
  final review = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final date = (m['date'] as Timestamp?)?.toDate();
    return Scaffold(
      appBar: AppBar(title: Text(m['name'])),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        SelectableText(
            '📍 ${m['city']} ${m['to']}\n'
            '${date == null ? '' : '📅 ${date.day}/${date.month}/${date.year}\n'}'
            '📞 ${m['phone']}\n📸 ${m['insta']}\n\n${m['desc']}',
            style: const TextStyle(fontSize: 17, height: 1.7)),
        if (m['paper'] != '') Image.memory(base64Decode(m['paper'])),
        if (m['uid'] == me)
          TextButton(
              onPressed: () async {
                await ref.delete();
                if (context.mounted) Navigator.pop(context);
              },
              child: const Icon(Icons.delete))
        else ...[
          input('review', review),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var n = 1; n <= 5; n++)
              IconButton(
                icon: const Icon(Icons.star, color: sun),
                tooltip: '$n',
                onPressed: () async {
                  await ref.collection('ratings').doc(me)
                      .set({'stars': n, 'text': review.text.trim()});
                  if (context.mounted) say(context, '$n/5 ✅');
                },
              ),
          ]),
        ],
        StreamBuilder(
          stream: ref.collection('ratings').snapshots(),
          builder: (context, s) {
            final r = s.data?.docs ?? [];
            if (r.isEmpty) return const SizedBox();
            final avg = r.fold<num>(0, (a, d) => a + d['stars']) / r.length;
            return Column(children: [
              Text('⭐ ${avg.toStringAsFixed(1)} (${r.length})'),
              for (final d in r)
                ListTile(title: Text(d['text']), leading: Text('⭐${d['stars']}')),
            ]);
          },
        ),
      ]),
    );
  }
}

class Add extends StatefulWidget {
  const Add(this.kind, {super.key});
  final String kind;
  @override
  State<Add> createState() => _AddState();
}

class _AddState extends State<Add> {
  final name = TextEditingController(), phone = TextEditingController(),
      insta = TextEditingController(), desc = TextEditingController(),
      from = TextEditingController(text: city), to = TextEditingController();
  String photo = '', paper = '';
  DateTime? date;

  Future<String> pick(double width) async {
    final x = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: width, imageQuality: 50);
    if (x == null) return '';
    final b = await x.readAsBytes();
    return b.length > 300000 ? '' : base64Encode(b);
  }

  Future<void> save() async {
    final k = widget.kind;
    final dated = k == 'ride' || k == 'event';
    if ([name, phone, from, desc].any((c) => c.text.trim().isEmpty) ||
        (k == 'ride' && to.text.trim().isEmpty) ||
        (dated && date == null) ||
        (!dated && photo.isEmpty) ||
        (k == 'barber' && paper.isEmpty)) {
      say(context, t('fill'));
      return;
    }
    await (dated ? posts.doc() : posts.doc('${me}_$k')).set({
      'uid': me, 'kind': k, 'country': country, 'lat': lat, 'lng': lng,
      'name': name.text.trim(), 'phone': phone.text.trim(),
      'insta': insta.text.trim(), 'desc': desc.text.trim(),
      'city': from.text.trim(), 'to': to.text.trim(),
      'photo': photo, 'paper': paper,
      'date': date == null ? null : Timestamp.fromDate(date!),
    });
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final dated = widget.kind == 'ride' || widget.kind == 'event';
    return Scaffold(
      appBar: AppBar(title: Text(t('add'))),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        input('name', name),
        input('phone', phone),
        input('insta', insta),
        input('city', from),
        if (widget.kind == 'ride') input('to', to),
        input('desc', desc, lines: 4),
        if (dated)
          OutlinedButton(
            onPressed: () async {
              final d = await showDatePicker(
                  context: context,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)));
              if (mounted && d != null) {
                setState(() => date = DateTime(d.year, d.month, d.day, 23, 59));
              }
            },
            child: Text(date == null ? t('date') : '${date!.day}/${date!.month}'),
          ),
        OutlinedButton(
          onPressed: () async {
            final s = await pick(300);
            if (mounted) setState(() => photo = s);
          },
          child: Text('${t('photo')} ${photo.isEmpty ? '' : '✅'}'),
        ),
        if (widget.kind == 'barber')
          OutlinedButton(
            onPressed: () async {
              final s = await pick(700);
              if (mounted) setState(() => paper = s);
            },
            child: Text('${t('diploma')} ${paper.isEmpty ? '' : '✅'}'),
          ),
        FilledButton(onPressed: save, child: Text(t('save'))),
      ]),
    );
  }
}
