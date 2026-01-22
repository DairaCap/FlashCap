import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'package:flashcap/screens/login_screen.dart';
import 'package:flashcap/screens/descks_screen.dart';

// TODO: Agrega tu propia configuración de Firebase desde la consola de Firebase.
// Sigue las instrucciones en https://firebase.flutter.dev/docs/overview
const firebaseOptions = FirebaseOptions(
  apiKey: "AIzaSyAb4sXlJ0elmZVnQklVNUt_N5kDncYY3wA",
  authDomain: "flashcap",
  projectId: "flashcap-f36d2",
  storageBucket: "flashcap-f36d2.firebasestorage.app",
  messagingSenderId: "497881236352",
  appId: "1:497881236352:android:9fc29c7c1a89978a187765",
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    // 2. Usa las opciones generadas automáticamente
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const LearningApp());
}

// --- App Principal ---
class LearningApp extends StatelessWidget {
  const LearningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App de Aprendizaje',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        fontFamily: 'Nunito',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4A90E2),
          primary: const Color(0xFF4A90E2),
          secondary: const Color(0xFFF5A623),
          background: const Color(0xFFF7F8FA),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 1,
          iconTheme: IconThemeData(color: Color(0xFF4A4A4A)),
          titleTextStyle: TextStyle(
            color: Color(0xFF4A4A4A),
            fontFamily: 'Nunito',
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      home: const AuthWrapper(),
    );
  }
}

// --- Gestor de Autenticación ---
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData) {
          return const DecksScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
