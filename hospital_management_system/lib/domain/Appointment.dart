import 'package:hospital_management_system/domain/Doctor.dart';
import 'package:hospital_management_system/domain/Patient.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

enum AppointmentStatus { Scheduled, Completed, Cancelled }

class Appointment {
  final String id;
  final Patient patient;
  final Doctor doctor;
  DateTime _date;
  String _notes;
  AppointmentStatus _status;

  Appointment({
    required this.patient,
    required this.doctor,
    required DateTime date,
    String notes = '',
    AppointmentStatus status = AppointmentStatus.Scheduled,
  })  : id = const Uuid().v4().substring(0, 8),
        _date = date,
        _notes = notes,
        _status = status;

  DateTime get date => _date;
  String get notes => _notes;
  AppointmentStatus get status => _status;

  bool markCompleted() {
    if (_status == AppointmentStatus.Completed) return false;
    _status = AppointmentStatus.Completed;
    print('Appointment $id marked as completed.');
    return true;
  }

  void addNotes(String note) {
    final newNote = note.trim();
    if (newNote.isEmpty) return;
    _notes = _notes.isEmpty ? newNote : '$_notes\n$newNote';
  }

  bool isUpcoming() => _date.isAfter(DateTime.now());
  bool isPast() => _date.isBefore(DateTime.now());

  void viewDetails() {
    final formatter = DateFormat('yyyy-MM-dd : hh:mm a');
    final statusName = _status.toString().split('.').last;
    print('Appointment ID: $id');
    print('Patient: ${patient.name}');
    print('Doctor: ${doctor.name}');
    print('Date: ${formatter.format(_date)}');
    print('Status: $statusName');
    if (_notes.isNotEmpty) print('Notes: $_notes');
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'patientId': patient.id,
      'doctorId': doctor.id,
      'date': _date.toIso8601String(),
      'notes': _notes,
      'status': _status.toString().split('.').last,
    };
  }

  static Appointment fromJson(Map<String, dynamic> json, Patient patient, Doctor doctor) {
    return Appointment._withId(
      id: json['id'] as String,
      patient: patient,
      doctor: doctor,
      date: DateTime.parse(json['date'] as String),
      notes: json['notes'] as String,
      status: AppointmentStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => AppointmentStatus.Scheduled,
      ),
    );
  }

  Appointment._withId({
    required this.id,
    required this.patient,
    required this.doctor,
    required DateTime date,
    required String notes,
    required AppointmentStatus status,
  })  : _date = date,
        _notes = notes,
        _status = status;
}
