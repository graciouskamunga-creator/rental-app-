import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'booking.dart';

class DetailsScreen extends StatelessWidget {
  final String apartmentId;
  const DetailsScreen({super.key, required this.apartmentId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Apartment Details"), backgroundColor: Colors.blueAccent),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection("apartments").doc(apartmentId).get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final data = snapshot.data!.data() as Map<String, dynamic>?;

          if (data == null) return const Center(child: Text("Apartment not found"));

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              data["imageUrl"] != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(data["imageUrl"], height: 200, fit: BoxFit.cover),
                    )
                  : Container(height: 200, color: Colors.blueAccent.withOpacity(0.2)),
              const SizedBox(height: 16),
              Text(data["title"] ?? "Apartment", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),

              const SizedBox(height: 8),
              Text("Price: MWK ${data["price"]}", style: const TextStyle(fontSize: 18, color: Colors.blueAccent)),

              const SizedBox(height: 8),
              Text("Location: ${data["location"] ?? "N/A"}"),

              const SizedBox(height: 12),
              Text(data["description"] ?? ""),
              
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    padding: const EdgeInsets.all(14),
                  ),
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(
                      builder: (_) => BookingScreen(apartmentId: apartmentId),
                    ));
                  },
                  child: const Text("Book Now"),
                ),
              )
            ]),
          );
        },
      ),
    );
  }
}
