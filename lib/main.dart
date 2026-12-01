import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/repositories/catalogo_repository.dart';
import 'data/services/firestore_catalogo_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final remoto = await _inicializarCatalogoRemoto();
  runApp(MyApp(catalogo: CatalogoRepository(remoto: remoto)));
}

Future<FirestoreCatalogoService?> _inicializarCatalogoRemoto() async {
  const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  const appId = String.fromEnvironment('FIREBASE_APP_ID');
  const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  const senderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  if ([apiKey, appId, projectId, senderId].any((valor) => valor.isEmpty)) {
    return null;
  }

  try {
    final app = await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        projectId: projectId,
        messagingSenderId: senderId,
      ),
    ).timeout(const Duration(seconds: 5));
    return FirestoreCatalogoService(FirebaseFirestore.instanceFor(app: app));
  } on Exception catch (erro) {
    debugPrint('Firebase indisponível na inicialização (${erro.runtimeType}).');
    return null;
  }
}
