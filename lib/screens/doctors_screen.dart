//Loads doctors via ServiceScope.of(context).api.fetchDoctors()
//shows "Hello, <email>" (K.greeting)
//provides loading (K.doctorsLoading) and error + Retry (K.doctorsError) states
//passes id, name, and city to BookingScreen through its constructor

import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/doctor.dart';
import '../theme.dart';
import 'appointments_screen.dart';
import 'booking_screen.dart';
import 'login_screen.dart';

class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  List<Doctor> _doctors = const [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  Future<void> _loadDoctors() async {
    final api = ServiceScope.of(context).api;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final doctors = await api.fetchDoctors();
      if (!mounted) return;
      setState(() {
        _doctors = doctors;
        _isLoading = false;
      });
    } catch (e, stackTrace) {
      debugPrint('fetchDoctors error: $e\n$stackTrace');
      if (!mounted) return;
      setState(() {
        _error =
            'Failed to load doctors. Please check your connection and try again.';
        _isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    final auth = ServiceScope.of(context).auth;
    final navigator = Navigator.of(context);
    await auth.signOut();
    if (!mounted) return;
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _openAppointments() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AppointmentsScreen()),
    );
  }

  void _openBooking(Doctor doctor) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookingScreen(
          doctorId: doctor.id,
          doctorName: doctor.name,
          city: doctor.city,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = ServiceScope.of(context).auth.currentEmail ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctors'),
        actions: [
          IconButton(
            key: K.openAppointments,
            icon: const Icon(Icons.calendar_today),
            tooltip: 'My appointments',
            onPressed: _openAppointments,
          ),
          IconButton(
            key: K.logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(kPagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Hello, $email',
                key: K.greeting,
                style: kSecondaryTextStyle,
              ),
              const SizedBox(height: 12),
              Expanded(child: _buildContent()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(key: K.doctorsLoading),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error!,
              key: K.doctorsError,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red, fontSize: 14),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadDoctors,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      itemCount: _doctors.length,
      separatorBuilder: (_, _) => const SizedBox(height: kCardSpacing),
      itemBuilder: (context, index) {
        final doctor = _doctors[index];
        return Card(
          key: K.doctorCard(doctor.id),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _openBooking(doctor),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: kPrimaryColor,
                    foregroundColor: Colors.white,
                    child: Icon(Icons.person),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(doctor.name, style: kNameTextStyle),
                        const SizedBox(height: 2),
                        Text(doctor.city, style: kSecondaryTextStyle),
                        const SizedBox(height: 2),
                        Text(doctor.phone, style: kSecondaryTextStyle),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}