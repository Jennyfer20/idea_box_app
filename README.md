# idea_box_app

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

---

## Firebase configuration

Cette application utilise Firebase (core + Firestore) pour stocker les idées.
Avant de lancer le projet, procédez comme suit :

1. Installez le CLI FlutterFire :
   ```sh
   dart pub global activate flutterfire_cli
   ```
2. Connectez-vous à votre compte Firebase :
   ```sh
   flutterfire login
   ```
3. Configurez votre projet depuis la racine du repo :
   ```sh
   flutterfire configure --project=<ID_DE_VOTRE_PROJET>
   ```
   Cela générera `lib/firebase_options.dart` avec les véritables options de
   connexion. Un stub est déjà présent pour permettre la compilation, mais
   l'appel à `Firebase.initializeApp` échouera tant que le fichier n'est pas
   rempli.

