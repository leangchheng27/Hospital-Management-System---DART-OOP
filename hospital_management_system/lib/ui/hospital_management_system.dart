import 'dart:io';
import 'package:intl/intl.dart';
import 'package:hospital_management_system/domain/Hospital.dart';
import 'package:hospital_management_system/domain/Doctor.dart';
import 'package:hospital_management_system/domain/Patient.dart';
import 'package:hospital_management_system/domain/Appointment.dart';
import '../../data/storage_service.dart';

Future<void> runConsole() async {
  // Load existing data from JSON files
  final hospital = await StorageService.loadHospital();

  await _runApp(hospital);
}

Future<void> _runApp(Hospital hospital) async {
  while (true) {
    _clear();
    print('=== Hospital Management (Console) ===');
    print('1) List Doctors');
    print('2) List Patients');
    print('3) Add Doctor');
    print('4) Add Patient');
    print('5) Add Doctor Available Time');
    print('6) Schedule Appointment');
    print('7) Cancel Appointment');
    print('8) View All Appointments');
    print('9) Mark Appointment as Completed');
    print('10) Add Patient Medical History');
    print('0) Exit');

    final choice = _promptInt('Choose an option', min: 0, max: 10);
    _clear();

    switch (choice) {
      case 1:
        _listDoctors(hospital.doctors);
        break;
      case 2:
        _listPatients(hospital.patients);
        break;
      case 3:
        _addDoctor(hospital);
        await StorageService.saveHospital(hospital);
        break;
      case 4:
        _addPatient(hospital);
        await StorageService.saveHospital(hospital);
        break;
      case 5:
        _addDoctorSlot(hospital, hospital.doctors);
        await StorageService.saveHospital(hospital);
        break;
      case 6:
        _scheduleAppointment(hospital, hospital.doctors, hospital.patients);
        await StorageService.saveHospital(hospital);
        break;
      case 7:
        _cancelAppointment(hospital, hospital.doctors);
        await StorageService.saveHospital(hospital);
        break;
      case 8:
        _viewAllAppointments(hospital.doctors);
        break;
      case 9:
        _markAppointmentCompleted(hospital.doctors);
        await StorageService.saveHospital(hospital);
        break;
      case 10:
        _addPatientHistory(hospital.patients);
        await StorageService.saveHospital(hospital);
        break;
      case 0:
        print('Goodbye!');
        return;
    }
    _pause();
  }
}

// UI flows

void _listDoctors(List<Doctor> doctors) {
  print('--- Doctors ---');
  if (doctors.isEmpty) {
    print('No doctors yet.');
  } else {
    for (var i = 0; i < doctors.length; i++) {
      final d = doctors[i];
      print('[${i + 1}] ${d.name} (id: ${d.id}, age: ${d.age}, gender: ${d.gender})');
      if (d.availableTime.isEmpty) {
        print('    No available slots.');
      } else {
        final fmt = DateFormat('yyyy-MM-dd : hh:mm a');
        final slots = d.availableTime.toList()..sort();
        for (final s in slots) {
          print('    - ${fmt.format(s)}');
        }
      }
      if (d.appointments.isNotEmpty) {
        print('    Appointments: ${d.appointments.length}');
      }
    }
  }
}

void _listPatients(List<Patient> patients) {
  print('--- Patients ---');
  if (patients.isEmpty) {
    print('No patients yet.');
  } else {
    for (var i = 0; i < patients.length; i++) {
      final p = patients[i];
      print('[${i + 1}] ${p.name} (id: ${p.id}, age: ${p.age}, gender: ${p.gender})');
      if (p.medicalHistory.isNotEmpty) {
        print('    Medical History:');
        for (final note in p.medicalHistory) {
          print('      - $note');
        }
      }
      if (p.appointments.isNotEmpty) {
        print('    Appointments: ${p.appointments.length}');
      }
    }
  }
}

void _addDoctor(Hospital hospital) {
  print('--- Add Doctor ---');
  final name = _prompt('Name');
  final id = _prompt('ID');
  final age = _promptInt('Age', min: 18, max: 120);
  final gender = _prompt('Gender');

  final doc = Doctor(
    name: name,
    id: id,
    age: age,
    gender: gender,
    appointments: [],
    availableTime: {},
  );
  hospital.addDoctor(doc);
}

void _addPatient(Hospital hospital) {
  print('--- Add Patient ---');
  final name = _prompt('Name');
  final id = _prompt('ID');
  final age = _promptInt('Age', min: 0, max: 130);
  final gender = _prompt('Gender');

  final pat = Patient(
    name: name,
    id: id,
    age: age,
    gender: gender,
    appointments: [],
  );
  hospital.addPatient(pat);
}

void _addDoctorSlot(Hospital hospital, List<Doctor> doctors) {
  print('--- Add Doctor Available Time ---');
  if (doctors.isEmpty) {
    print('No doctors available. Add a doctor first.');
    return;
  }
  final doctor = _choose<Doctor>(
    doctors,
    'doctor',
    (d) => '${d.name} (id: ${d.id}, age: ${d.age}, gender: ${d.gender})',
  );

  final day = _pickDay();
  _clear();
  final dateTime = _pickTime(day);

  // We call Doctor API directly for availability management.
  doctor.addAvailableTime(dateTime);
}

void _scheduleAppointment(Hospital hospital, List<Doctor> doctors, List<Patient> patients) {
  print('--- Schedule Appointment ---');
  if (doctors.isEmpty || patients.isEmpty) {
    print('Need at least one doctor and one patient.');
    return;
  }

  final patient = _choose<Patient>(
    patients,
    'patient',
    (p) => '${p.name} (id: ${p.id}, age: ${p.age}, gender: ${p.gender})',
  );

  final doctor = _choose<Doctor>(
    doctors,
    'doctor',
    (d) => '${d.name} (id: ${d.id}, age: ${d.age}, gender: ${d.gender})',
  );

  // Display doctor's available time slots
  _clear();
  print('--- Available time slots for Dr. ${doctor.name} ---');
  if (doctor.availableTime.isEmpty) {
    print('No available slots for this doctor.');
    return;
  }

  final fmt = DateFormat('yyyy-MM-dd : hh:mm a');
  final sortedSlots = doctor.availableTime.toList()..sort();
  for (var i = 0; i < sortedSlots.length; i++) {
    print('[${i + 1}] ${fmt.format(sortedSlots[i])}');
  }

  final slotIdx = _promptInt('Select time slot (number)', min: 1, max: sortedSlots.length) - 1;
  final dateTime = sortedSlots[slotIdx];

  final notes = _prompt('Notes (optional)');

  // Let Hospital orchestrate the scheduling and side effects/prints.
  hospital.scheduleAppointment(patient, doctor, dateTime, notes);
}

void _cancelAppointment(Hospital hospital, List<Doctor> doctors) {
  print('--- Cancel Appointment ---');
  if (doctors.isEmpty) {
    print('No doctors available.');
    return;
  }

  // Choose doctor first; then choose which of their appointments to cancel.
  final doctor = _choose<Doctor>(
    doctors,
    'doctor',
    (d) => '${d.name} (id: ${d.id}, age: ${d.age}, gender: ${d.gender})',
  );

  if (doctor.appointments.isEmpty) {
    print('This doctor has no appointments to cancel.');
    return;
  }

  print('Appointments for Dr. ${doctor.name}:');
  final fmt = DateFormat('yyyy-MM-dd : hh:mm a');
  final appts = [...doctor.appointments]..sort((a, b) => a.date.compareTo(b.date));
  final appt = _choose<Appointment>(
    appts,
    'appointment',
    (a) {
      final statusName = a.status.toString().split('.').last;
      return '${a.patient.name} at ${fmt.format(a.date)} (status: $statusName)';
    },
  );

  hospital.cancelAppointment(appt);
}

void _viewAllAppointments(List<Doctor> doctors) {
  print('--- All Appointments (by doctor) ---');
  if (doctors.isEmpty) {
    print('No doctors available.');
    return;
  }
  for (final d in doctors) {
    if (d.appointments.isEmpty) continue;
    print('\nDoctor: ${d.name}');
    final sorted = [...d.appointments]..sort((a, b) => a.date.compareTo(b.date));
    for (final a in sorted) {
      print('');
      a.viewDetails();
    }
  }
}

void _addPatientHistory(List<Patient> patients) {
  print('--- Add Patient Medical History ---');
  if (patients.isEmpty) {
    print('No patients available.');
    return;
  }
  _listPatients(patients);
  final pIdx = _promptInt('Select patient (number)', min: 1, max: patients.length) - 1;
  final patient = patients[pIdx];
  final note = _prompt('Enter note');
  patient.addMedicalHistory(note);
}

void _markAppointmentCompleted(List<Doctor> doctors) {
  print('--- Mark Appointment as Completed ---');
  if (doctors.isEmpty) {
    print('No doctors available.');
    return;
  }

  final doctor = _choose<Doctor>(
    doctors,
    'doctor',
    (d) => '${d.name} (id: ${d.id}, age: ${d.age}, gender: ${d.gender})',
  );

  if (doctor.appointments.isEmpty) {
    print('This doctor has no appointments.');
    return;
  }

  print('Appointments for Dr. ${doctor.name}:');
  final fmt = DateFormat('yyyy-MM-dd : hh:mm a');
  final appts = [...doctor.appointments]..sort((a, b) => a.date.compareTo(b.date));
  final appt = _choose<Appointment>(
    appts,
    'appointment',
    (a) {
      final statusName = a.status.toString().split('.').last;
      return '${a.patient.name} at ${fmt.format(a.date)} (status: $statusName)';
    },
  );

  if (appt.markCompleted()) {
    print('✓ Appointment marked as completed!');
  } else {
    print('This appointment is already completed.');
  }
}

// Helpers

String _prompt(String message) {
  stdout.write('$message: ');
  return stdin.readLineSync() ?? '';
}

int _promptInt(String message, {int? min, int? max}) {
  while (true) {
    stdout.write('$message: ');
    final line = stdin.readLineSync();
    final val = int.tryParse((line ?? '').trim());
    if (val != null && (min == null || val >= min) && (max == null || val <= max)) {
      return val;
    }
    print('Please enter a valid number${min != null ? ' >= $min' : ''}${max != null ? ' <= $max' : ''}.');
  }
}

DateTime? _promptDateTime(String message) {
  // Accept common formats: 24h or 12h with AM/PM
  // Examples:
  //  - 2025-01-02 10:00
  //  - 2025-01-02 10:00 AM
  final formats = [
    DateFormat('yyyy-MM-dd HH:mm'),
    DateFormat('yyyy-MM-dd hh:mm a'),
  ];
  stdout.write('$message: ');
  final input = (stdin.readLineSync() ?? '').trim();
  for (final f in formats) {
    try {
      return f.parseStrict(input);
    } catch (_) {}
  }
  return null;
}

void _pause() {
  stdout.write('\nPress Enter to continue...');
  stdin.readLineSync();
}

void _clear() {
  if (Platform.isWindows) {
    stdout.write('\x1B[2J\x1B[0;0H');
  } else {
    stdout.write('\x1B[2J\x1B[H');
  }
}

// Generic chooser for lists
T _choose<T>(List<T> items, String label, String Function(T) lineBuilder) {
  if (items.isEmpty) {
    print('No $label(s) available.');
    throw StateError('No $label(s) available');
  }
  for (var i = 0; i < items.length; i++) {
    print('[${i + 1}] ${lineBuilder(items[i])}');
  }
  final idx = _promptInt('Select $label (number)', min: 1, max: items.length) - 1;
  return items[idx];
}

// Pick a day: today, tomorrow, or custom date
DateTime _pickDay() {
  print('--- Pick a day ---');
  print('1) Today');
  print('2) Tomorrow');
  print('3) Custom date (YYYY-MM-DD)');
  final choice = _promptInt('Choose day', min: 1, max: 3);
  
  switch (choice) {
    case 1:
      return DateTime.now();
    case 2:
      return DateTime.now().add(const Duration(days: 1));
    case 3:
      while (true) {
        stdout.write('Enter date (YYYY-MM-DD): ');
        final input = (stdin.readLineSync() ?? '').trim();
        try { 
          final dt = DateTime.parse(input);
          return dt;
        } catch (e) {
          print('Invalid format. Use YYYY-MM-DD (e.g., 2025-01-02)');
        }
      }
    default:
      throw StateError('Invalid choice');
  }
}

// Pick a custom time: hour (0-23) and minute (0, 15, 30, 45)
DateTime _pickTime(DateTime day) {
  print('--- Pick a time ---');
  final hour = _promptInt('Hour (0-23)', min: 0, max: 23);
  print('Minute options:');
  print('1) :00');
  print('2) :15');
  print('3) :30');
  print('4) :45');
  final minuteChoice = _promptInt('Choose minute', min: 1, max: 4);
  final minute = [0, 15, 30, 45][minuteChoice - 1];
  
  return DateTime(day.year, day.month, day.day, hour, minute);
}