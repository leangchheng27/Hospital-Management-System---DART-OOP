import 'dart:io';
import 'dart:convert';
import 'package:hospital_management_system/domain/Hospital.dart';
import 'package:hospital_management_system/domain/Doctor.dart';
import 'package:hospital_management_system/domain/Patient.dart';
import 'package:hospital_management_system/domain/Appointment.dart';

// AI generated 
class StorageService {
  // Use paths relative to current working directory
  static const String _doctorsFile = 'data/doctors.json';
  static const String _patientsFile = 'data/patients.json';
  static const String _appointmentsFile = 'data/appointments.json';

  /// Save hospital data to separate JSON files
  static Future<void> saveHospital(Hospital hospital) async {
    try {
      // Ensure directory exists
      await Directory('data').create(recursive: true);
      
      // Save doctors
      final doctorsJson = hospital.doctors.map((d) => d.toJson()).toList();
      await File(_doctorsFile).writeAsString(jsonEncode(doctorsJson)
          .replaceAll('},{', '},\n{')
          .replaceAll('[{', '[\n{')
          .replaceAll('}]', '}\n]'));
      
      // Save patients
      final patientsJson = hospital.patients.map((p) => p.toJson()).toList();
      await File(_patientsFile).writeAsString(jsonEncode(patientsJson)
          .replaceAll('},{', '},\n{')
          .replaceAll('[{', '[\n{')
          .replaceAll('}]', '}\n]'));
      
      // Save appointments
      final appointmentsJson = hospital.appointments.map((a) => a.toJson()).toList();
      await File(_appointmentsFile).writeAsString(jsonEncode(appointmentsJson)
          .replaceAll('},{', '},\n{')
          .replaceAll('[{', '[\n{')
          .replaceAll('}]', '}\n]'));
    } catch (e) {
      print('Error saving: $e');
    }
  }

  /// Load hospital data from separate JSON files
  static Future<Hospital> loadHospital() async {
    try {
      // Load doctors
      final doctorsList = await _loadDoctors();
      
      // Load patients
      final patientsList = await _loadPatients();
      
      // Load appointments and rebuild relationships
      final appointmentsList = await _loadAppointments(doctorsList, patientsList);
      
      // Rebuild appointment relationships
      for (final appt in appointmentsList) {
        appt.doctor.addAppointmentInternal(appt);
        appt.patient.addAppointmentInternal(appt);
      }
      
      return Hospital(
        doctors: doctorsList,
        patients: patientsList,
        appointments: appointmentsList,
      );
    } catch (e) {
      return Hospital(patients: [], doctors: [], appointments: []);
    }
  }

  static Future<List<Doctor>> _loadDoctors() async {
    final file = File(_doctorsFile);
    if (!file.existsSync()) {
      return [];
    }
    final jsonString = await file.readAsString();
    final jsonList = jsonDecode(jsonString) as List;
    return jsonList.map((json) => Doctor.fromJson(json as Map<String, dynamic>)).toList();
  }

  static Future<List<Patient>> _loadPatients() async {
    final file = File(_patientsFile);
    if (!file.existsSync()) return [];
    final jsonString = await file.readAsString();
    final jsonList = jsonDecode(jsonString) as List;
    return jsonList.map((json) => Patient.fromJson(json as Map<String, dynamic>)).toList();
  }

  static Future<List<Appointment>> _loadAppointments(List<Doctor> doctors, List<Patient> patients) async {
    final file = File(_appointmentsFile);
    if (!file.existsSync()) return [];
    final jsonString = await file.readAsString();
    final jsonList = jsonDecode(jsonString) as List;
    
    final appointments = <Appointment>[];
    for (final json in jsonList) {
      final apptJson = json as Map<String, dynamic>;
      final doctorId = apptJson['doctorId'] as String;
      final patientId = apptJson['patientId'] as String;
      
      final doctor = doctors.firstWhere((d) => d.id == doctorId, orElse: () => throw Exception('Doctor $doctorId not found'));
      final patient = patients.firstWhere((p) => p.id == patientId, orElse: () => throw Exception('Patient $patientId not found'));
      
      appointments.add(Appointment.fromJson(apptJson, patient, doctor));
    }
    return appointments;
  }
}
