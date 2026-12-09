import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'services/belanja_service.dart';
import 'services/database_helper.dart';
import 'services/pengaturan_service.dart';
import 'services/resep_cloud_service.dart';
import 'services/resep_repository.dart';
import 'services/wikibuku_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Cache bawaan Firestore dimatikan karena cache lokal aplikasi ini adalah
  // SQLite (lihat ResepRepository).
  final firestore = FirebaseFirestore.instance
    ..settings = const Settings(persistenceEnabled: false);
  final prefs = await SharedPreferences.getInstance();

  final dbHelper = DatabaseHelper();

  runApp(
    AplikasiResep(
      authService: AuthService(FirebaseAuth.instance, firestore),
      resepRepository: ResepRepository(dbHelper, ResepCloudService(firestore)),
      belanjaService: BelanjaService(dbHelper),
      pengaturanService: PengaturanService(prefs),
      wikibukuService: WikibukuService(),
    ),
  );
}
