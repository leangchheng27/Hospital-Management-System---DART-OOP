import 'package:hospital_management_system/domain/Doctor.dart';
import 'package:hospital_management_system/domain/Appointment.dart';
import 'package:hospital_management_system/domain/Patient.dart';
import 'package:test/test.dart';

void main() {
  Doctor makeDoctor({String id = 'd1'}) => Doctor(
        name: 'Dr. Strange',
        id: id,
        age: 45,
        gender: 'M',
        appointments: [],
        availableTime: {},
      );

  Patient makePatient({String id = 'p1'}) => Patient(
        name: 'Bob',
        id: id,
        age: 28,
        gender: 'M',
        appointments: [],
      );

  group('Doctor', () {
    test('availableTime getter is unmodifiable', () {
      final doc = makeDoctor();
      final slot = DateTime(2025, 1, 1, 9);
      expect(() => doc.availableTime.add(slot), throwsUnsupportedError);
    });

    test('addAvailableTime adds unique slots only', () {
      final doc = makeDoctor();
      final slot = DateTime(2025, 1, 1, 9);
      doc.addAvailableTime(slot);
      expect(doc.availableTime.contains(slot), isTrue);
      expect(doc.availableTime.length, 1);
      doc.addAvailableTime(slot); // duplicate
      expect(doc.availableTime.length, 1);
    });

    test('appointments getter is unmodifiable', () {
      final doc = makeDoctor();
      final pat = makePatient();
      final appt = Appointment(
        patient: pat,
        doctor: doc,
        date: DateTime(2025, 1, 1, 9),
      );
      doc.addAppointmentInternal(appt);
      expect(doc.appointments.length, 1);
      expect(() => doc.appointments.add(appt), throwsUnsupportedError);
    });

    test('removeAvailableTime removes existing slot', () {
      final doc = makeDoctor();
      final slot = DateTime(2025, 1, 1, 10);
      doc.addAvailableTime(slot);
      expect(doc.availableTime.contains(slot), isTrue);
      
      doc.removeAvailableTime(slot);
      expect(doc.availableTime.contains(slot), isFalse);
    });

    test('removeAppointmentInternal removes appointment', () {
      final doc = makeDoctor();
      final pat = makePatient();
      final appt = Appointment(
        patient: pat,
        doctor: doc,
        date: DateTime(2025, 1, 1, 11),
      );
      doc.addAppointmentInternal(appt);
      expect(doc.appointments.length, 1);
      
      doc.removeAppointmentInternal(appt);
      expect(doc.appointments.length, 0);
    });

    test('toJson serializes doctor correctly', () {
      final doc = Doctor(
        name: 'Dr. Smith',
        id: 'DS',
        age: 45,
        gender: 'F',
        appointments: [],
        availableTime: {DateTime(2025, 5, 10, 9, 0)},
      );

      final json = doc.toJson();
      expect(json['name'], 'Dr. Smith');
      expect(json['id'], 'DS');
      expect(json['age'], 45);
      expect(json['gender'], 'F');
      expect(json['availableTime'], hasLength(1));
      expect(json['availableTime'][0], '2025-05-10T09:00:00.000');
    });

    test('fromJson deserializes doctor correctly', () {
      final json = {
        'name': 'Dr. Jones',
        'id': 'DJ',
        'age': 50,
        'gender': 'M',
        'availableTime': ['2025-05-10T09:00:00.000', '2025-05-11T10:00:00.000'],
      };

      final doc = Doctor.fromJson(json);
      expect(doc.name, 'Dr. Jones');
      expect(doc.id, 'DJ');
      expect(doc.age, 50);
      expect(doc.gender, 'M');
      expect(doc.availableTime.length, 2);
      expect(doc.appointments, isEmpty);
    });
  });
}
