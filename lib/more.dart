import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'main.dart';

Widget avatar(String photo, [double r = 24]) => CircleAvatar(
      radius: r,
      backgroundColor: light,
      backgroundImage: photo.isEmpty ? null : MemoryImage(base64Decode(photo)),
      child: photo.isEmpty
          ? Icon(Icons.person, size: r, color: Colors.white)
          : null,
    );

void say(BuildContext c, String t) =>
    ScaffoldMessenger.of(c).showSnackBar(SnackBar(content: Text(t)));

class Gate extends StatelessWidget {
  const Gate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(myId)
          .snapshots(),
      builder: (context, snap) {
        if (snap.hasError) {
          return Scaffold(body: Center(child: Text('${snap.error}')));
        }
        if (!snap.hasData) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }
        final me = snap.data!.data();
        return me == null ? const Profile() : Main(me);
      },
    );
  }
}

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final first = TextEditingController();
  final last = TextEditingController();
  String photo = '';

  Future<void> pick() async {
    final x = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 300, imageQuality: 60);
    if (x == null) return;
    final bytes = await x.readAsBytes();
    if (!mounted) return;
    if (bytes.length > 200000) {
      say(context, 'الصورة كبيرة، اختار وحدة أخرى');
      return;
    }
    setState(() => photo = base64Encode(bytes));
  }

  Future<void> save() async {
    if (first.text.trim().isEmpty || last.text.trim().isEmpty) {
      say(context, 'دخل السمية والنسب');
      return;
    }
    try {
      await FirebaseFirestore.instance.collection('users').doc(myId).set({
        'name': '${first.text.trim()} ${last.text.trim()}',
        'photo': photo,
      });
    } on FirebaseException catch (e) {
      if (mounted) say(context, e.message ?? e.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(padding: const EdgeInsets.all(24), children: [
        const SizedBox(height: 40),
        Center(child: GestureDetector(onTap: pick, child: avatar(photo, 60))),
        TextButton(onPressed: pick, child: const Text('زيد صورة (اختياري)')),
        TextField(controller: first, decoration: field('السمية', Icons.person)),
        const SizedBox(height: 12),
        TextField(controller: last, decoration: field('النسب', Icons.badge)),
        const SizedBox(height: 24),
        gradButton('حفظ', save),
      ]),
    );
  }
}

class Main extends StatelessWidget {
  const Main(this.me, {super.key});
  final Map<String, dynamic> me;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          foregroundColor: Colors.white,
          flexibleSpace:
              Container(decoration: const BoxDecoration(gradient: grad)),
          title: Row(children: [
            avatar(me['photo'], 18),
            const SizedBox(width: 8),
            Expanded(child: Text(me['name'])),
          ]),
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
            tabs: [Tab(text: 'قلب'), Tab(text: 'زيد رحلة'), Tab(text: 'رحلاتي')],
          ),
        ),
        body: TabBarView(children: [
          const Find(),
          Publish(me),
          Trips(trips.where('uid', isEqualTo: myId)),
        ]),
      ),
    );
  }
}

class Find extends StatefulWidget {
  const Find({super.key});

  @override
  State<Find> createState() => _FindState();
}

class _FindState extends State<Find> {
  String? from, to;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        cityBox('منين غادي تمشي؟', from, (v) => setState(() => from = v)),
        cityBox('فين بغيتي تمشي؟', to, (v) => setState(() => to = v)),
        if (from != null && to != null)
          Expanded(
            child: Trips(
              trips.where('cities', arrayContains: to),
              from: from,
              key: ValueKey('$from-$to'),
            ),
          ),
      ]),
    );
  }
}

class Trips extends StatelessWidget {
  const Trips(this.query, {this.from, super.key});
  final Query<Map<String, dynamic>> query;
  final String? from;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: query.snapshots(),
      builder: (context, snap) {
        if (snap.hasError) return Center(child: Text('${snap.error}'));
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final now = DateTime.now();
        final docs = snap.data!.docs.where((d) {
          final onWay = from == null ||
              d['from'] == from ||
              (d['stops'] as List).contains(from);
          return onWay && (d['date'] as Timestamp).toDate().isAfter(now);
        }).toList();
        if (docs.isEmpty) {
          return const Center(child: Text('ما كاين حتى رحلة دابا'));
        }
        return ListView(children: [for (final d in docs) card(d)]);
      },
    );
  }

  Widget card(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    final t = (m['date'] as Timestamp).toDate();
    final minute = t.minute.toString().padLeft(2, '0');
    return box(ListTile(
      leading: avatar(m['photo'] ?? ''),
      title: Text('من ${m['from']} إلى ${m['to']}',
          style: const TextStyle(color: dark, fontWeight: FontWeight.bold)),
      subtitle: SelectableText(
        '${m['name'] ?? ''}\n'
        '📅 ${t.day}/${t.month}  🕒 ${t.hour}:$minute  💺 ${m['seats']}\n'
        '📞 ${m['phone']}\n📸 ${m['insta'] ?? ''}',
        style: const TextStyle(height: 1.7),
      ),
      trailing: m['uid'] == myId
          ? IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: () => d.reference.delete(),
            )
          : null,
    ));
  }
}

class Publish extends StatefulWidget {
  const Publish(this.me, {super.key});
  final Map<String, dynamic> me;

  @override
  State<Publish> createState() => _PublishState();
}

class _PublishState extends State<Publish> {
  String? from, to;
  final stops = <String>{};
  DateTime? date;
  int seats = 3;
  final phone = TextEditingController();
  final insta = TextEditingController();

  Future<void> pickDate() async {
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (d == null || !mounted) return;
    final h = await showTimePicker(
        context: context, initialTime: TimeOfDay.now());
    if (h == null || !mounted) return;
    setState(
        () => date = DateTime(d.year, d.month, d.day, h.hour, h.minute));
  }

  Future<void> save() async {
    if (from == null ||
        to == null ||
        from == to ||
        date == null ||
        date!.isBefore(DateTime.now()) ||
        phone.text.trim().isEmpty ||
        insta.text.trim().isEmpty) {
      say(context, 'عمر كاع الخانات ووقت مازال ما فات');
      return;
    }
    final way = stops.where((c) => c != from && c != to).toList();
    try {
      await trips.add({
        'uid': myId,
        'name': widget.me['name'],
        'photo': widget.me['photo'],
        'from': from,
        'to': to,
        'stops': way,
        'cities': [...way, to],
        'date': Timestamp.fromDate(date!),
        'seats': seats,
        'phone': phone.text.trim(),
        'insta': insta.text.trim(),
      });
      if (mounted) say(context, 'تزادت الرحلة ✅');
    } on FirebaseException catch (e) {
      if (mounted) say(context, e.message ?? e.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      cityBox('منين غادي', from, (v) => setState(() => from = v)),
      cityBox('فين غادي', to, (v) => setState(() => to = v)),
      box(ExpansionTile(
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
        title: Text(date == null
            ? 'اختار النهار والوقت'
            : '${date!.day}/${date!.month}  ${date!.hour}:'
                '${date!.minute.toString().padLeft(2, '0')}'),
        onTap: pickDate,
      )),
      box(ListTile(
        title: Text('البلايص: $seats'),
        trailing: DropdownButton<int>(
          value: seats,
          items: [
            for (var i = 1; i <= 7; i++)
              DropdownMenuItem(value: i, child: Text('$i')),
          ],
          onChanged: (v) => setState(() => seats = v!),
        ),
      )),
      TextField(
        controller: phone,
        keyboardType: TextInputType.phone,
        decoration: field('النمرة (ضروري)', Icons.phone),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: insta,
        decoration: field('إنستغرام (ضروري)', Icons.camera_alt),
      ),
      const SizedBox(height: 16),
      gradButton('نشر الرحلة', save),
    ]);
  }
}
