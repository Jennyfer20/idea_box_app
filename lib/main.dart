import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'providers/idea_provider.dart';
import 'screens/home_screen.dart';

// Couleurs du guide (RGBA(0; 120; 212; 1) = #0078D4)
const Color kPrimaryColor = Color(0xFF0078D4);
const Color kSecondaryColor = Color(0xFF005A9E);
const Color kBackgroundColor = Color(0xFFF8F9FA);

// 🔥 POINT D'ENTRÉE DE L'APPLICATION
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔥 INITIALISATION DE FIREBASE
  bool firebaseReady = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseReady = true;
  } catch (e) {
    debugPrint('Firebase non configuré : $e');
  }

  runApp(MyApp(firebaseReady: firebaseReady));
}

class MyApp extends StatelessWidget {
  final bool firebaseReady;

  const MyApp({super.key, required this.firebaseReady});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => IdeaProvider(),
      child: MaterialApp(
        title: 'Boîte à Idées',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: kPrimaryColor,
            primary: kPrimaryColor,
            secondary: kSecondaryColor,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: kPrimaryColor,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: kPrimaryColor,
            foregroundColor: Colors.white,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: kPrimaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
        home: firebaseReady ? const HomeScreen() : const FirebaseSetupScreen(),
      ),
    );
  }
}

// 🔧 ÉCRAN AFFICHÉ SI FIREBASE N'EST PAS ENCORE CONFIGURÉ
class FirebaseSetupScreen extends StatelessWidget {
  const FirebaseSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F4FD),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 64, color: kPrimaryColor),
              const SizedBox(height: 24),
              const Text(
                'Firebase non configuré',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: kPrimaryColor,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Pour utiliser cette application, vous devez connecter un projet Firebase.',
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),
              const SizedBox(height: 32),
              _buildStep('1', 'Installez la CLI Firebase et FlutterFire :',
                  'npm install -g firebase-tools\ndart pub global activate flutterfire_cli'),
              const SizedBox(height: 16),
              _buildStep(
                  '2', 'Connectez-vous à Firebase :', 'firebase login'),
              const SizedBox(height: 16),
              _buildStep('3', 'Configurez votre projet (dans ce dossier) :',
                  'flutterfire configure --project=VOTRE_PROJECT_ID'),
              const SizedBox(height: 16),
              _buildStep('4', 'Relancez l\'application :', 'flutter run'),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: const Text(
                  '💡 Créez un projet Firebase gratuit sur console.firebase.google.com\n'
                  'puis activez Firestore dans la section "Build > Firestore Database".',
                  style: TextStyle(fontSize: 13, color: Colors.black87),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep(String number, String title, String command) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 12,
              backgroundColor: kPrimaryColor,
              child: Text(number,
                  style: const TextStyle(color: Colors.white, fontSize: 12)),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 14)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          margin: const EdgeInsets.only(left: 32),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.grey.shade900,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            command,
            style: const TextStyle(
              fontFamily: 'monospace',
              color: Colors.greenAccent,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}
