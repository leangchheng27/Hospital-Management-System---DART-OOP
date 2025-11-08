import 'package:hospital_management_system/domain/Hospital.dart';
import 'package:hospital_management_system/domain/Doctor.dart';
import 'package:hospital_management_system/domain/Patient.dart';
import 'package:test/test.dart';

void main() {
  Doctor makeDoctor({String id = 'd1'}) => Doctor(
        name: 'Dr. House',
        id: id,
        age: 50,
        gender: 'M',
        appointments: [],
        availableTime: {},
      );

  Patient makePatient({String id = 'p1'}) => Patient(
        name: 'Dana',
        id: id,
        age: 27,
        gender: 'F',
        appointments: [],
      );

  Hospital makeHospital({List<Patient>? patients, List<Doctor>? doctors}) => Hospital(
        patients: patients ?? [],
        doctors: doctors ?? [],
        appointments: [],
      );

  group('Hospital scheduling and cancellation', () {
    test('scheduleAppointment succeeds and updates doctor/patient/availability', () {
      final d = makeDoctor();
      final p = makePatient();
      final h = makeHospital(patients: [p], doctors: [d]);
      final slot = DateTime(2025, 1, 2, 10);
      d.addAvailableTime(slot);

      h.scheduleAppointment(p, d, slot, 'Checkup');

      expect(d.appointments.length, 1);
      expect(p.appointments.length, 1);
      expect(d.availableTime.contains(slot), isFalse);
    });

    test('double booking same doctor/time is prevented', () {
      final d = makeDoctor(id: 'dA');
      final p = makePatient(id: 'pA');
      final h = makeHospital(patients: [p], doctors: [d]);
      final slot = DateTime(2025, 1, 3, 9);
      d.addAvailableTime(slot);

      h.scheduleAppointment(p, d, slot, 'Visit 1');
      // Attempt the same slot again
      h.scheduleAppointment(p, d, slot, 'Visit 2');

      expect(d.appointments.length, 1);
      expect(p.appointments.length, 1);
    });

    test('patient busy prevents scheduling with another doctor at same time', () {
      final d1 = makeDoctor(id: 'd1');
      final d2 = makeDoctor(id: 'd2');
      final p = makePatient(id: 'pB');
      final h = makeHospital(patients: [p], doctors: [d1, d2]);
      final slot = DateTime(2025, 1, 4, 14);
      d1.addAvailableTime(slot);
      d2.addAvailableTime(slot);

      h.scheduleAppointment(p, d1, slot, 'First');
      h.scheduleAppointment(p, d2, slot, 'Should be blocked');

      expect(d1.appointments.length, 1);
      expect(d2.appointments.length, 0);
      expect(p.appointments.length, 1);
    });

    test('cancelAppointment removes from both sides and restores availability', () {
      final d = makeDoctor(id: 'dC');
      final p = makePatient(id: 'pC');
      final h = makeHospital(patients: [p], doctors: [d]);
      final slot = DateTime(2025, 1, 5, 16);
      d.addAvailableTime(slot);

      h.scheduleAppointment(p, d, slot, 'To cancel');
      final appt = d.appointments.first; // retrieve created appointment

      h.cancelAppointment(appt);
      expect(d.appointments, isEmpty);
      expect(p.appointments, isEmpty);
      expect(d.availableTime.contains(slot), isTrue);
    });

    test('scheduling with unregistered doctor or patient does nothing', () {
      final registeredDoctor = makeDoctor(id: 'regD');
      final registeredPatient = makePatient(id: 'regP');
      final h = makeHospital(patients: [registeredPatient], doctors: [registeredDoctor]);

      final unregisteredDoctor = makeDoctor(id: 'unregD');
      final unregisteredPatient = makePatient(id: 'unregP');
      final slot = DateTime(2025, 1, 6, 11);
      unregisteredDoctor.addAvailableTime(slot);

      // Unregistered doctor
      h.scheduleAppointment(registeredPatient, unregisteredDoctor, slot, 'Nope');
      expect(unregisteredDoctor.appointments, isEmpty);
      expect(registeredPatient.appointments, isEmpty);

      // Unregistered patient
      registeredDoctor.addAvailableTime(slot);
      h.scheduleAppointment(unregisteredPatient, registeredDoctor, slot, 'Nope');
      expect(registeredDoctor.appointments, isEmpty);
      expect(unregisteredPatient.appointments, isEmpty);
    });
  });

  group('Hospital management', () {
    test('addDoctor adds unique doctor only', () {
      final h = makeHospital();
      final d1 = makeDoctor(id: 'D1');
      final d2 = makeDoctor(id: 'D1'); // duplicate ID

      h.addDoctor(d1);
      expect(h.doctors.length, 1);
      
      h.addDoctor(d2); // should be rejected
      expect(h.doctors.length, 1);
    });

    test('addPatient adds unique patient only', () {
      final h = makeHospital();
      final p1 = makePatient(id: 'P1');
      final p2 = makePatient(id: 'P1'); // duplicate ID

      h.addPatient(p1);
      expect(h.patients.length, 1);
      
      h.addPatient(p2); // should be rejected
      expect(h.patients.length, 1);
    });

    test('doctors getter returns unmodifiable list', () {
      final d = makeDoctor();
      final h = makeHospital(doctors: [d]);
      
      expect(h.doctors.length, 1);
      expect(() => h.doctors.add(d), throwsUnsupportedError);
    });

    test('patients getter returns unmodifiable list', () {
      final p = makePatient();
      final h = makeHospital(patients: [p]);
      
      expect(h.patients.length, 1);
      expect(() => h.patients.add(p), throwsUnsupportedError);
    });

    test('appointments getter returns unmodifiable list', () {
      final d = makeDoctor();
      final p = makePatient();
      final h = makeHospital(patients: [p], doctors: [d]);
      final slot = DateTime(2025, 2, 1, 10);
      d.addAvailableTime(slot);
      
      h.scheduleAppointment(p, d, slot, 'Test');
      expect(h.appointments.length, 1);
      expect(() => h.appointments.add(h.appointments.first), throwsUnsupportedError);
    });
  });
}
