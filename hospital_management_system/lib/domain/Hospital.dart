import 'package:hospital_management_system/domain/Appointment.dart';
import 'package:hospital_management_system/domain/Doctor.dart';
import 'package:hospital_management_system/domain/Patient.dart';
import 'package:intl/intl.dart';

class Hospital {
  final List<Patient> _patients;
  final List<Doctor> _doctors;
  final List<Appointment> _appointments;

  Hospital(
      {required List<Patient> patients,
      required List<Doctor> doctors,
      required List<Appointment> appointments})
      : _appointments = appointments,
        _doctors = doctors,
        _patients = patients;

  void addPatient(Patient patient) {
    if (_patients.any((p) => p.id == patient.id)) {
      print('Patient with id ${patient.id} already exists.');
      return;
    }
    _patients.add(patient);
  }

  void addDoctor(Doctor doctor) {
    if (_doctors.any((d) => d.id == doctor.id)) {
      print('Doctor with id ${doctor.id} already exists.');
      return;
    }
    _doctors.add(doctor);
  }

  void scheduleAppointment(
      Patient patient, Doctor doctor, DateTime time, String notes) {
    var formatter =
        DateFormat('yyyy-MM-dd : hh:mm a'); // 12-hour format with AM/PM

    if (!_doctors.contains(doctor)) {
      print('Doctor ${doctor.name} is not registered in this hospital.');
      return;
    }
    if (!_patients.contains(patient)) {
      print('Patient ${patient.name} is not registered in this hospital.');
      return;
    }
    if (!doctor.availableTime.contains(time)) {
      var formatter = DateFormat('yyyy-MM-dd : hh:mm a');
      print(
          'Doctor ${doctor.name} is not available at ${formatter.format(time)}');
      return;
    }
    bool patientBusy = patient.appointments.any((a) => a.date == time);
    if (patientBusy) {
      var formatter = DateFormat('yyyy-MM-dd : hh:mm a');
      print(
          "Sorry, ${patient.name} already has an appointment at ${formatter.format(time)}");
      return;
    }

    Appointment newAppointment = Appointment(
        patient: patient,
        doctor: doctor,
        date: time,
        notes: notes,
        status: AppointmentStatus.Scheduled);

    _appointments.add(newAppointment);
    doctor.addAppointmentInternal(newAppointment);
    patient.addAppointmentInternal(newAppointment);
    doctor.removeAvailableTime(time);

    print(
        'Appointment successfully scheduled for ${patient.name} with Dr. ${doctor.name} at ${formatter.format(time)}');
  }

  void cancelAppointment(Appointment appointment) {
    var formatter =
        DateFormat('yyyy-MM-dd : hh:mm a'); // 12-hour format with AM/PM

    if (!_appointments.contains(appointment)) {
      print('Appointment not found in the system.');
      return;
    }

    _appointments.removeWhere((a) => a.id == appointment.id);
    appointment.doctor.removeAppointmentInternal(appointment);
    appointment.patient.removeAppointmentInternal(appointment);
    appointment.doctor.addAvailableTime(appointment.date);

    print(
        'Appointment canceled for ${appointment.patient.name} with Dr. ${appointment.doctor.name} at ${formatter.format(appointment.date)}');
  }

  // Getters for storage service
  List<Doctor> get doctors => List.unmodifiable(_doctors);
  List<Patient> get patients => List.unmodifiable(_patients);
  List<Appointment> get appointments => List.unmodifiable(_appointments);
}
