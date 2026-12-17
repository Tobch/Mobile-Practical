// I, Ahmed Tabbash (20P1076), did this exam alone, without help from other students, and used AI only as allowed in section 8.1 and declared in my AI chat history.
//initializes Firebase with DefaultFirebaseOptions.currentPlatform
//mounts MediBookApp with the three concrete service implementations.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'data/sqflite_appointment_store.dart';
import 'firebase_options.dart';
import 'services/firebase_auth_service.dart';
import 'services/http_doctor_api.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    MediBookApp(
      auth: FirebaseAuthService(),
      api: HttpDoctorApi(),
      store: SqfliteAppointmentStore(),
    ),
  );
}