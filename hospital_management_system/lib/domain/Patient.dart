import 'package:hospital_management_system/domain/Appointment.dart';
import 'package:hospital_management_system/domain/Person.dart';

class Patient extends Person {
  final List<String> _medicalHistory;
  final List<Appointment> _appointments;

  Patient({
    required super.name,
    required super.id,
    required super.age,
    required super.gender,
    List<String>? medicalHistory,
    required List<Appointment> appointments,
  })  : _appointments = appointments,
        _medicalHistory = medicalHistory ?? [];

  List<String> get medicalHistory => List.unmodifiable(_medicalHistory);
  List<Appointment> get appointments => List.unmodifiable(_appointments);

// Used by Hospital to keep state consistent
  void addAppointmentInternal(Appointment a) {
    if (_appointments.any((x) => x.id == a.id)) return;
    _appointments.add(a);
  }

  void removeAppointmentInternal(Appointment a) {
    _appointments.removeWhere((x) => x.id == a.id);
  }

  void addMedicalHistory(String note) {
    if (note.trim().isEmpty) {
      print('Cannot add empty note!');
    } else {
      _medicalHistory.add(note);
      print('Note added: $note');
    }
  }

  // JSON serialization
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'id': id,
      'age': age,
      'gender': gender,
      'medicalHistory': _medicalHistory,
    };
  }

  static Patient fromJson(Map<String, dynamic> json) {
    return Patient(
      name: json['name'] as String,
      id: json['id'] as String,
      age: json['age'] as int,
      gender: json['gender'] as String,
      medicalHistory: List<String>.from(json['medicalHistory'] as List),
      appointments: [],
    );
  }
}
