import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: AuthWrapper());
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return CircularProgressIndicator();
        }
        if (snapshot.hasData) {
          return HomePage();
        }
        return Login();
      },
    );
  }
}

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _email = TextEditingController();
  final _pw = TextEditingController();
  final _auth = FirebaseAuth.instance;

  // Tambahan untuk validasi
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _email.dispose();
    _pw.dispose();
    super.dispose();
  }

  // Fungsi validasi email
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email tidak boleh kosong';
    }

    // Regex untuk validasi format email
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Format email tidak valid';
    }

    return null;
  }

  // Fungsi validasi password
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password tidak boleh kosong';
    }

    if (value.length < 6) {
      return 'Password minimal 6 karakter';
    }

    return null;
  }

  Future<void> _login() async {
    // Cek validasi terlebih dahulu
    if (!_formKey.currentState!.validate()) {
      return; // Jika validasi gagal, stop
    }

    try {
      await _auth.signInWithEmailAndPassword(
        email: _email.text,
        password: _pw.text,
      );
    } on FirebaseAuthException catch (e) {
      print("Login Gagal : ${e}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // TextField Email dengan validasi
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: TextFormField(
                  controller: _email,
                  decoration: InputDecoration(labelText: "email"),
                  validator: _validateEmail,
                ),
              ),
              // TextField Password dengan validasi
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.0),
                child: TextFormField(
                  controller: _pw,
                  decoration: InputDecoration(labelText: "password"),
                  obscureText: true,
                  validator: _validatePassword,
                ),
              ),
              SizedBox(height: 20),
              FloatingActionButton(onPressed: _login, child: Text("Login")),
            ],
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: Colors.blueGrey,
      body: Text("Halaman Utama : ${user?.email}"),
    );
  }
}
