import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'booking_status.dart';

class PaymentScreen extends StatelessWidget {
  final String bookingId;
  const PaymentScreen({super.key, required this.bookingId});

  Future<void> _pay(BuildContext context) async {
    await FirebaseFirestore.instance.collection("bookings").doc(bookingId).update({
      "status": "paid",
      "paidAt": FieldValue.serverTimestamp(),
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => BookingStatusScreen(bookingId: bookingId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Payment"), backgroundColor: Colors.blueAccent),
      body: Center(
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, padding: const EdgeInsets.all(14)),
          onPressed: () => _pay(context),
          child: const Text("Simulate Payment Success"),
        ),
      ),
    );
  }
}
