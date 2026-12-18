//Exposes the required final fields (doctorId, doctorName, city)
//displays the doctor inside a soft teal tinted card (K.bookingDoctorCard)
//uses read-only TextFormFields backed by showDatePicker (past dates disabled) and showTimePicker (yyyy-MM-dd and HH:mm)
//validates all four fields using lib/utils/validators.dart
//saves via ServiceScope.of(context).store.insert(...), shows "Booking saved", and opens AppointmentsScreen


import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';
import '../theme.dart';
import '../utils/validators.dart';
import '../variant.dart';
import 'appointments_screen.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.city,
  });

//Accepts doctorId , doctorName , and city as public final constructor fields
  final int doctorId;
  final String doctorName;
  final String city;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _patientNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _timeController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isSaving = false;

  @override
  void dispose() {
    _patientNameController.dispose();
    _phoneController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 2, 12, 31),
    );
    if (picked == null || !mounted) return;

    final formatted =
        '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    setState(() {
      _selectedDate = picked;
      _dateController.text = formatted;
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked == null || !mounted) return;

    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    setState(() {
      _selectedTime = picked;
      _timeController.text = formatted;
    });
  }
//validates the form, inserts the Appointment into SQLite,
  Future<void> _confirmBooking() async {
    if (!_formKey.currentState!.validate()) return;

    final services = ServiceScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    setState(() {
      _isSaving = true;
    });

    try {
      final appointment = Appointment(
        doctorId: widget.doctorId,
        doctorName: widget.doctorName,
        patientName: _patientNameController.text.trim(),
        phone: _phoneController.text.trim(),
        date: _dateController.text.trim(),
        time: _timeController.text.trim(),
        userEmail: services.auth.currentEmail ?? '',
      );

      await services.store.insert(appointment);
      if (!mounted) return;
//shows the Booking saved SnackBar, and navigates to AppointmentsScreen .
      messenger.showSnackBar(
        const SnackBar(content: Text('Booking saved')),
      );
      navigator.pushReplacement(
        MaterialPageRoute(builder: (_) => const AppointmentsScreen()),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(kPagePadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  key: K.bookingDoctorCard,
                  color: const Color(0xFFE0F2F1),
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
                              Text(
                                'Dr. ${widget.doctorName}',
                                style: kNameTextStyle,
                              ),
                              const SizedBox(height: 2),
                              Text(widget.city, style: kSecondaryTextStyle),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Patient name *',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  key: K.patientName,
                  controller: _patientNameController,
                  validator: validatePatientName,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: 'Full name',
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Phone *',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  key: K.phone,
                  controller: _phoneController,
                  validator: validatePhone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    hintText: '11 digits, starts $phonePrefix',
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Date *',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  key: K.date,
                  controller: _dateController,
                  readOnly: true,
                  validator: validateDate,
                  onTap: _pickDate,
                  decoration: const InputDecoration(
                    hintText: 'yyyy-MM-dd',
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Time *',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  key: K.time,
                  controller: _timeController,
                  readOnly: true,
                  validator: validateTime,
                  onTap: _pickTime,
                  decoration: const InputDecoration(
                    hintText: 'HH:mm',
                    suffixIcon: Icon(Icons.access_time),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  key: K.confirm,
                  onPressed: _isSaving ? null : _confirmBooking,
                  child: const Text('Confirm booking'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}