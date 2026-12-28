import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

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
      title: 'Netqasmo',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snap) =>
            snap.data == null ? const Login() : const Home(),
      ),
    );
  }
}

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
      appBar: AppBar(title: const Text('نتقاسمو')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          TextField(
            controller: pass,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'كلمة السر'),
          ),
          const SizedBox(height: 16),
          FilledButton(
              onPressed: () => submit(false), child: const Text('دخول')),
          TextButton(
              onPressed: () => submit(true),
              child: const Text('حساب جديد')),
          Text(error, style: const TextStyle(color: Colors.red)),
        ],
      ),
    );
  }
}

class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('نتقاسمو')),
      body: Center(
        child: FilledButton(
          onPressed: () => FirebaseAuth.instance.signOut(),
          child: const Text('خروج'),
        ),
      ),
    );
  }
}
