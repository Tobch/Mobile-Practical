// PUBLIC sample tests – run them with:   flutter test test/public
// The real grader runs ~40 HIDDEN tests of the same style on every requirement.
// Passing these does NOT mean full marks; failing them means the grader
// cannot even reach your screens (check your keys and the code contract).
//
// Before running, pass your variant like the grader does, e.g.:
//   flutter test test/public --dart-define=PHONE_PREFIX=011 --dart-define=SORT_DESC=false
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:medibook/contract/keys.dart';
import 'package:medibook/data/sqflite_appointment_store.dart';
import 'package:medibook/models/appointment.dart';
import 'package:medibook/models/doctor.dart';
import 'package:medibook/utils/validators.dart';

import 'helpers.dart';

void main() {
  testWidgets('Login has the keyed fields and buttons', (t) async {
    await launch(t);
    expect(find.byKey(K.email), findsOneWidget);
    expect(find.byKey(K.password), findsOneWidget);
    expect(find.byKey(K.signIn), findsOneWidget);
    expect(find.byKey(K.register), findsOneWidget);
  });

  testWidgets('Sign in opens Doctors and lists doctor cards', (t) async {
    await launch(t);
    await loginAs(t);
    expect(find.byKey(K.greeting), findsOneWidget);
    expect(find.byKey(K.doctorCard(1)), findsOneWidget);
  });

  test('Doctor.fromJson reads the nested city', () {
    final d = Doctor.fromJson(jsonDecode(
        '{"id":1,"name":"Leanne Graham","phone":"1-770","address":{"city":"Gwenborough"}}'));
    expect(d.city, 'Gwenborough');
  });

  test('Patient name is required', () {
    expect(validatePatientName(''), 'Enter the patient name');
  });

  test('Time is required', () {
    expect(validateTime(''), 'Choose a time');
    expect(validateTime(null), 'Choose a time');
    expect(validateTime('10:30'), isNull);
  });

  testWidgets('Empty booking form shows the four messages and saves nothing', (t) async {
    final env = await launch(t);
    await loginAs(t);
    await openBooking(t, 1);
    await tapKey(t, K.confirm);
    expect(find.text('Enter the patient name'), findsOneWidget);
    expect(find.text('Enter a phone number'), findsOneWidget);
    expect(find.text('Choose a date'), findsOneWidget);
    expect(find.text('Choose a time'), findsOneWidget);
    expect(env.store.items, isEmpty);
  });

  test('Store saves and reads back a booking', () async {
    sqfliteFfiInit();
    final dir = Directory.systemTemp.createTempSync('pub_');
    final store = SqfliteAppointmentStore(factory: databaseFactoryFfi, path: '${dir.path}/medibook.db');
    await store.insert(const Appointment(
        doctorId: 1, doctorName: 'Leanne Graham', patientName: 'Ahmed', phone: '01012345678',
        date: '2026-12-20', time: '10:00', userEmail: testEmail));
    expect((await store.getAll()).single.patientName, 'Ahmed');
    await store.close();
  });

  testWidgets('Empty appointments message', (t) async {
    await launch(t);
    await loginAs(t);
    await tapKey(t, K.openAppointments);
    expect(find.text('No bookings yet.'), findsOneWidget);
  });
}
