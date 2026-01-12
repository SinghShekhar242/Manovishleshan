import 'package:flutter/material.dart';
import '../localization/translate.dart';

class DoctorAppointmentScreen extends StatelessWidget {
  const DoctorAppointmentScreen({super.key});

  final List<Map<String, String>> doctors = const [
    {
      "name": "Dr. Amit Patil",
      "speciality": "Psychiatrist",
    },
    {
      "name": "Dr. Sneha Kulkarni",
      "speciality": "Clinical Psychologist",
    },
    {
      "name": "Dr. Rahul Deshmukh",
      "speciality": "Mental Health Counselor",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E1628),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E1628),
        title: Text(t(context, "doctor_appointment")),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: doctors.length,
        itemBuilder: (context, index) {
          final d = doctors[index];
          return Card(
            color: const Color(0xFF17223B),
            child: ListTile(
              title: Text(d['name']!, style: const TextStyle(color: Colors.white)),
              subtitle: Text(d['speciality']!,
                  style: const TextStyle(color: Color(0xFFA8B2D1))),
              trailing: ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(t(context, "appointment_booked")),
                      content: Text(
                          "${t(context, "appointment_with")} ${d['name']}"),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("OK"),
                        )
                      ],
                    ),
                  );
                },
                child: Text(t(context, "book")),
              ),
            ),
          );
        },
      ),
    );
  }
}
