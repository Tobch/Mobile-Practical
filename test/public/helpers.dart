// Shared fakes and helpers for the MediBook autograder.
// `medibook` is replaced with the student's package name by grade.py.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:medibook/app.dart';
import 'package:medibook/contract/keys.dart';
import 'package:medibook/contract/services.dart';
import 'package:medibook/models/appointment.dart';
import 'package:medibook/models/doctor.dart';

// ---- Variant (passed by grade.py with --dart-define) ----------------------
const String variantPrefix = String.fromEnvironment('PHONE_PREFIX', defaultValue: '010');
const bool variantNewestFirst = bool.fromEnvironment('SORT_DESC');

/// A valid 11-digit phone for this student's variant.
String validPhone() => (variantPrefix + '98765432109').substring(0, 11);

/// A phone that is 11 digits and starts with 01 but uses a DIFFERENT operator prefix.
String otherPrefixPhone() {
  const all = ['010', '011', '012', '015'];
  final other = all.firstWhere((p) => p != variantPrefix);
  return (other + '98765432109').substring(0, 11);
}

const testEmail = 'student@test.com';
const testPassword = 'secret123';

final sampleDoctors = <Doctor>[
  const Doctor(id: 1, name: 'Leanne Graham', city: 'Gwenborough', phone: '1-770-736-8031 x56442'),
  const Doctor(id: 2, name: 'Ervin Howell', city: 'Wisokyburgh', phone: '010-692-6593 x09125'),
  const Doctor(id: 3, name: 'Clementine Bauch', city: 'McKenziehaven', phone: '1-463-123-4447'),
];

// ---- Fakes -----------------------------------------------------------------
class FakeAuth implements AuthService {
  String? _email;
  String? failWith; // when set, signIn/register throw AuthFailure(failWith)
  final calls = <String>[];

  @override
  String? get currentEmail => _email;

  @override
  Future<void> signIn(String email, String password) async {
    calls.add('signIn:$email:$password');
    if (failWith != null) throw AuthFailure(failWith!);
    _email = email;
  }

  @override
  Future<void> register(String email, String password) async {
    calls.add('register:$email:$password');
    if (failWith != null) throw AuthFailure(failWith!);
    _email = email;
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    _email = null;
  }
}

class FakeApi implements DoctorApi {
  FakeApi({List<Doctor>? doctors}) : doctors = doctors ?? sampleDoctors;
  List<Doctor> doctors;
  Completer<List<Doctor>>? pending;
  Object? error;
  int calls = 0;

  @override
  Future<List<Doctor>> fetchDoctors() {
    calls++;
    if (pending != null) return pending!.future;
    if (error != null) return Future.error(error!);
    return Future.value(List.of(doctors));
  }
}

class FakeStore implements AppointmentStore {
  final items = <Appointment>[];
  final deleted = <int>[];
  int _nextId = 1;

  Appointment _withId(Appointment a, int id) => Appointment(
        id: id,
        doctorId: a.doctorId,
        doctorName: a.doctorName,
        patientName: a.patientName,
        phone: a.phone,
        date: a.date,
        time: a.time,
        userEmail: a.userEmail,
      );

  void seed(Appointment a) => items.add(_withId(a, _nextId++));

  @override
  Future<int> insert(Appointment appointment) async {
    final id = _nextId++;
    items.add(_withId(appointment, id));
    return id;
  }

  /// Already sorted in the variant's order (sorting itself is tested on the
  /// real sqflite store).
  @override
  Future<List<Appointment>> getAll() async {
    final list = List.of(items)
      ..sort((a, b) => '${a.date} ${a.time}'.compareTo('${b.date} ${b.time}'));
    return variantNewestFirst ? list.reversed.toList() : list;
  }

  @override
  Future<void> delete(int id) async {
    deleted.add(id);
    items.removeWhere((a) => a.id == id);
  }

  @override
  Future<void> close() async {}
}

class Env {
  Env(this.auth, this.api, this.store);
  final FakeAuth auth;
  final FakeApi api;
  final FakeStore store;
}

// ---- Pumping helpers ---------------------------------------------------------

/// Pumps frame by frame. Unlike pumpAndSettle it never times out while a
/// progress indicator is spinning.
Future<void> settle(WidgetTester t, [int frames = 15]) async {
  for (var i = 0; i < frames; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// 360 x 800 logical pixels, like a typical phone.
void phoneScreen(WidgetTester t) {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 3.0;
  addTearDown(t.view.reset);
}

Future<Env> launch(WidgetTester t, {FakeAuth? auth, FakeApi? api, FakeStore? store}) async {
  phoneScreen(t);
  final env = Env(auth ?? FakeAuth(), api ?? FakeApi(), store ?? FakeStore());
  await t.pumpWidget(MediBookApp(auth: env.auth, api: env.api, store: env.store));
  await settle(t, 3);
  return env;
}

Future<void> tapKey(WidgetTester t, Key key, {int frames = 15}) async {
  final f = find.byKey(key);
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await settle(t, frames);
}

Future<void> fillLogin(WidgetTester t, {String email = testEmail, String password = testPassword}) async {
  await t.enterText(find.byKey(K.email), email);
  await t.enterText(find.byKey(K.password), password);
  await t.pump();
}

/// Signs in through the Login screen and waits for Doctors.
Future<void> loginAs(WidgetTester t, {String email = testEmail}) async {
  await fillLogin(t, email: email);
  await tapKey(t, K.signIn);
}

/// From Doctors, opens Booking for [doctorId].
Future<void> openBooking(WidgetTester t, int doctorId) async {
  await tapKey(t, K.doctorCard(doctorId));
}

Finder textIn(Key container, String text) => find.descendant(
      of: find.byKey(container),
      matching: find.textContaining(text),
      matchRoot: true,
    );

TextStyle? resolvedStyle(WidgetTester t, Finder textFinder) =>
    t.renderObject<RenderParagraph>(textFinder.first).text.style;

int _channel(Color c, int shift) => (c.value >> shift) & 0xFF; // ignore: deprecated_member_use

bool isRed(Color? c) =>
    c != null && _channel(c, 16) >= 150 && _channel(c, 8) <= 110 && _channel(c, 0) <= 110;

bool sameColor(Color? a, int argb) => a != null && a.value == argb; // ignore: deprecated_member_use

String two(int n) => n.toString().padLeft(2, '0');
