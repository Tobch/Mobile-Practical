//Reads saved rows via ServiceScope.of(context).store.getAll()
//displays "Total: <n>" and "No bookings yet." (K.emptyAppointments) when empty
//renders each card with the stored yyyy-MM-dd date and HH:mm time
//prompts a confirmation dialog (K.cancelDelete / K.confirmDelete) before deleting


import 'package:flutter/material.dart';

import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../models/appointment.dart';
import '../theme.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  List<Appointment> _appointments = const [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }
//Calls store.getAll() to load saved bookings already ordered newest-first
  Future<void> _loadAppointments() async {
    final store = ServiceScope.of(context).store;
    final items = await store.getAll();
    if (!mounted) return;
    setState(() {
      _appointments = items;
      _isLoading = false;
    });
  }

  Future<void> _confirmDelete(Appointment appointment) async {
    final store = ServiceScope.of(context).store;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete appointment?'),
        content: Text(
          'Delete the booking for ${appointment.patientName} on ${appointment.date} at ${appointment.time}?',
        ),
        actions: [
          TextButton(
            key: K.cancelDelete,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: K.confirmDelete,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
//confirming calls store.delete(id) and refreshes the list
    if (confirmed != true || appointment.id == null || !mounted) return;
    await store.delete(appointment.id!);
    await _loadAppointments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My appointments')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(kPagePadding),
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _appointments.isEmpty
                  ? const Center(
                      child: Text(
                        'No bookings yet.',
                        key: K.emptyAppointments,
                        style: kSecondaryTextStyle,
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Total: ${_appointments.length}',
                          style: kSecondaryTextStyle,
                        ),
                        const SizedBox(height: 12),
                        Expanded(
                          child: ListView.separated(
                            itemCount: _appointments.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: kCardSpacing),
                            itemBuilder: (context, index) {
                              final appt = _appointments[index];
                              final id = appt.id!;
                              return Card(
                                key: K.appointmentCard(id),
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    14,
                                    12,
                                    6,
                                    12,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              appt.patientName,
                                              style: kNameTextStyle,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Dr. ${appt.doctorName}',
                                              style: kSecondaryTextStyle,
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${appt.date} · ${appt.time}',
                                              style: kSecondaryTextStyle,
                                            ),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        key: K.appointmentDelete(id),
                                        icon: const Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                        tooltip: 'Delete appointment',
                                        onPressed: () => _confirmDelete(appt),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
        ),
      ),
    );
  }
}