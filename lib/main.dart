import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'core/config/gift_emulator_config.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/drop_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FirebaseAuth? localAuth;
  FirebaseFirestore? localFirestore;
  if (GiftEmulatorConfig.enabled) {
    final localApp = await Firebase.initializeApp(
      name: 'memory-drop-gift-local',
      options: GiftEmulatorConfig.options,
    );
    localAuth = FirebaseAuth.instanceFor(app: localApp);
    localFirestore = FirebaseFirestore.instanceFor(app: localApp);
    await localAuth.useAuthEmulator(
      GiftEmulatorConfig.host,
      GiftEmulatorConfig.authPort,
      automaticHostMapping: false,
    );
    localFirestore.useFirestoreEmulator(
      GiftEmulatorConfig.host,
      GiftEmulatorConfig.firestorePort,
      automaticHostMapping: false,
    );
    localFirestore.settings = const Settings(persistenceEnabled: false);
  } else if (kIsWeb || defaultTargetPlatform == TargetPlatform.android) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  await Hive.initFlutter();

  await Hive.openBox('drops_cache');

  runApp(
    ProviderScope(
      overrides: [
        if (localAuth != null)
          firebaseAuthProvider.overrideWithValue(localAuth),
        if (localFirestore != null)
          firestoreProvider.overrideWithValue(localFirestore),
      ],
      child: const MemoryDropApp(),
    ),
  );
}
