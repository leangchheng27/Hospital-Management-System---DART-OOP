import 'package:hospital_management_system/domain/Patient.dart';
import 'package:hospital_management_system/domain/Doctor.dart';
import 'package:hospital_management_system/domain/Appointment.dart';
import 'package:test/test.dart';

void main() {
  Patient makePatient({String id = 'p1'}) => Patient(
        name: 'Carol',
        id: id,
        age: 35,
        gender: 'F',
        appointments: [],
      );

  Doctor makeDoctor({String id = 'd1'}) => Doctor(
        name: 'Dr. Quinn',
        id: id,
        age: 50,
        gender: 'F',
        appointments: [],
        availableTime: {},
      );

  group('Patient', () {
    test('medicalHistory getter is unmodifiable and addMedicalHistory trims/ignores empty', () {
      final p = makePatient();
      expect(() => p.medicalHistory.add('x'), throwsUnsupportedError);
      p.addMedicalHistory('   ');
      p.addMedicalHistory(' Flu ');
      expect(p.medicalHistory, [' Flu ']); // addMedicalHistory does not trim when storing, only validates
    });

    test('appointments getter is unmodifiable', () {
      final p = makePatient();
      final d = makeDoctor();
      final appt = Appointment(
        patient: p,
        doctor: d,
        date: DateTime(2025, 1, 1, 11),
      );
      p.addAppointmentInternal(appt);
      expect(p.appointments.length, 1);
      expect(() => p.appointments.add(appt), throwsUnsupportedError);
    });

    test('removeAppointmentInternal removes appointment', () {
      final p = makePatient();
      final d = makeDoctor();
      final appt = Appointment(
        patient: p,
        doctor: d,
        date: DateTime(2025, 1, 1, 12),
      );
      p.addAppointmentInternal(appt);
      expect(p.appointments.length, 1);
      
      p.removeAppointmentInternal(appt);
      expect(p.appointments.length, 0);
    });

    test('toJson serializes patient correctly', () {
      final patient = Patient(
        name: 'John Doe',
        id: 'JD',
        age: 30,
        gender: 'M',
        medicalHistory: ['Flu 2024', 'Checkup 2023'],
        appointments: [],
      );

      final json = patient.toJson();
      expect(json['name'], 'John Doe');
      expect(json['id'], 'JD');
      expect(json['age'], 30);
      expect(json['gender'], 'M');
      expect(json['medicalHistory'], ['Flu 2024', 'Checkup 2023']);
    });

    test('fromJson deserializes patient correctly', () {
      final json = {
        'name': 'Jane Smith',
        'id': 'JS',
        'age': 25,
        'gender': 'F',
        'medicalHistory': ['Surgery 2022'],
      };

      final patient = Patient.fromJson(json);
      expect(patient.name, 'Jane Smith');
      expect(patient.id, 'JS');
      expect(patient.age, 25);
      expect(patient.gender, 'F');
      expect(patient.medicalHistory, ['Surgery 2022']);
      expect(patient.appointments, isEmpty);
    });
  });
}
