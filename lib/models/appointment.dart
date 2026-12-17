//Matches the appointments SQLite table columns (id, doctorId, doctorName, patientName, phone, date, time, userEmail)
//Omitting id in toMap() when it is null keeps inserts clean for SQLite autoincrement while preserving id on existing rows
class Appointment {
  const Appointment({
    this.id,
    required this.doctorId,
    required this.doctorName,
    required this.patientName,
    required this.phone,
    required this.date,
    required this.time,
    required this.userEmail,
  });

  final int? id;
  final int doctorId;
  final String doctorName;
  final String patientName;
  final String phone;
  final String date;
  final String time;
  final String userEmail;

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'patientName': patientName,
      'phone': phone,
      'date': date,
      'time': time,
      'userEmail': userEmail,
    };
  }

  factory Appointment.fromMap(Map<String, Object?> map) {
    return Appointment(
      id: (map['id'] as num?)?.toInt(),
      doctorId: (map['doctorId'] as num).toInt(),
      doctorName: map['doctorName'] as String,
      patientName: map['patientName'] as String,
      phone: map['phone'] as String,
      date: map['date'] as String,
      time: map['time'] as String,
      userEmail: map['userEmail'] as String,
    );
  }
}