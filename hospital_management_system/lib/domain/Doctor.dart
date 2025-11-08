import 'package:hospital_management_system/domain/Appointment.dart';
import 'package:hospital_management_system/domain/Person.dart';
import 'package:intl/intl.dart';

class Doctor extends Person {
  final List<Appointment> _appointments;
  final Set<DateTime> _availableTime;

  Doctor(
      {required super.name,
      required super.id,
      required super.age,
      required super.gender,
      required List<Appointment> appointments,
      required Set<DateTime> availableTime})
      : _appointments = appointments,
        _availableTime = availableTime;

  List<Appointment> get appointments => List.unmodifiable(_appointments);
  Set<DateTime> get availableTime => Set.unmodifiable(_availableTime);

  void addAppointmentInternal(Appointment a) {
    if (_appointments.any((x) => x.id == a.id)) return; 
    _appointments.add(a);
  }

  void removeAppointmentInternal(Appointment a) {
    _appointments.removeWhere((x) => x.id == a.id);
  }

  void addAvailableTime(DateTime slot) {
    var formatter = DateFormat('yyyy-MM-dd : hh:mm a');

    if (_availableTime.contains(slot)) {
      print('You have already added this time slot!');
      return;
    } else {
      _availableTime.add(slot);
      print('Available time added successfully: ${formatter.format(slot)}');
    }
  }

  void removeAvailableTime(DateTime slot) {
    var formatter = DateFormat('yyyy-MM-dd : hh:mm a');

    if (_availableTime.contains(slot)) {
      _availableTime.remove(slot);
      print('Time slot ${formatter.format(slot)} remove successfully!');
    } else {
      print('There is no this time slot!');
    }
  }

  // JSON serialization
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'id': id,
      'age': age,
      'gender': gender,
      'availableTime': _availableTime.map((dt) => dt.toIso8601String()).toList(),
    };
  }

  static Doctor fromJson(Map<String, dynamic> json) {
    return Doctor(
      name: json['name'] as String,
      id: json['id'] as String,
      age: json['age'] as int,
      gender: json['gender'] as String,
      appointments: [],
      availableTime: (json['availableTime'] as List)
          .map((str) => DateTime.parse(str as String))
          .toSet(),
    );
  }
}
