import 'package:flutter/material.dart';

class ApartmentCard extends StatelessWidget {
  final Map<String, dynamic> apt;
  final VoidCallback onTap;
  const ApartmentCard({required this.apt, required this.onTap, super.key});
  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Row(children: [
          if ((apt['imageUrl'] ?? '') != '') ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(apt['imageUrl'], width: 110, height: 90, fit: BoxFit.cover)),
          Expanded(child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(apt['title'] ?? '', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text('${apt['location'] ?? ''} • ${apt['bedrooms'] ?? ''} bed', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 6),
              Text('MWK ${apt['price'] ?? ''}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold))
            ]),
          ))
        ]),
      ),
    );
  }
}
