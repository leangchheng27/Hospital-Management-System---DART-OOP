import 'package:hospital_management_system/domain/Appointment.dart';
import 'package:hospital_management_system/domain/Doctor.dart';
import 'package:hospital_management_system/domain/Patient.dart';
import 'package:test/test.dart';

void main() {
  Doctor makeDoctor({String id = 'd1'}) => Doctor(
        name: 'Dr. Who',
        id: id,
        age: 40,
        gender: 'M',
        appointments: [],
        availableTime: {},
      );

  Patient makePatient({String id = 'p1'}) => Patient(
        name: 'Alice',
        id: id,
        age: 30,
        gender: 'F',
        appointments: [],
      );

  group('Appointment', () {
    test('addNotes appends lines and ignores whitespace-only', () {
      final appt = Appointment(
        patient: makePatient(),
        doctor: makeDoctor(),
        date: DateTime(2025, 1, 1, 10),
      );

      appt.addNotes('  First  ');
      appt.addNotes('Second');
      appt.addNotes('   '); // ignored

      expect(appt.notes, 'First\nSecond');
    });

    test('markCompleted transitions once and is idempotent', () {
      final appt = Appointment(
        patient: makePatient(),
        doctor: makeDoctor(),
        date: DateTime(2025, 1, 1, 10),
      );

      expect(appt.status, AppointmentStatus.Scheduled);
      expect(appt.markCompleted(), isTrue);
      expect(appt.status, AppointmentStatus.Completed);
      expect(appt.markCompleted(), isFalse);
      expect(appt.status, AppointmentStatus.Completed);
    });

    test('isUpcoming and isPast reflect date correctly', () {
      final past = Appointment(
        patient: makePatient(id: 'p2'),
        doctor: makeDoctor(id: 'd2'),
        date: DateTime.now().subtract(const Duration(days: 1)),
      );
      final future = Appointment(
        patient: makePatient(id: 'p3'),
        doctor: makeDoctor(id: 'd3'),
        date: DateTime.now().add(const Duration(days: 1)),
      );

      expect(past.isPast(), isTrue);
      expect(past.isUpcoming(), isFalse);
      expect(future.isUpcoming(), isTrue);
      expect(future.isPast(), isFalse);
    });

    test('toJson serializes appointment correctly', () {
      final appt = Appointment(
        patient: makePatient(),
        doctor: makeDoctor(),
        date: DateTime(2025, 5, 10, 14, 30),
        notes: 'Checkup',
        status: AppointmentStatus.Scheduled,
      );

      final json = appt.toJson();
      expect(json['id'], isNotEmpty);
      expect(json['patientId'], 'p1');
      expect(json['doctorId'], 'd1');
      expect(json['date'], '2025-05-10T14:30:00.000');
      expect(json['notes'], 'Checkup');
      expect(json['status'], 'Scheduled');
    });

    test('fromJson deserializes appointment correctly', () {
      final patient = makePatient();
      final doctor = makeDoctor();
      final json = {
        'id': 'appt123',
        'patientId': 'p1',
        'doctorId': 'd1',
        'date': '2025-05-10T14:30:00.000',
        'notes': 'Follow-up',
        'status': 'Completed',
      };

      final appt = Appointment.fromJson(json, patient, doctor);
      expect(appt.id, 'appt123');
      expect(appt.patient, patient);
      expect(appt.doctor, doctor);
      expect(appt.date, DateTime(2025, 5, 10, 14, 30));
      expect(appt.notes, 'Follow-up');
      expect(appt.status, AppointmentStatus.Completed);
    });
  });
}
