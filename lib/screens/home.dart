import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'details.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  String _query = '';
  List<Map<String, dynamic>> _apartments = [];
  bool _loading = true;
  Set<Marker> _markers = {};
  GoogleMapController? _mapCtrl;

  @override
  void initState() {
    super.initState();
    _fetchApartments();
  }

  Future<void> _fetchApartments() async {
    setState(() => _loading = true);

    try {
      final snapshot = await _db
          .collection('apartments')
          .where('available', isEqualTo: true)
          .get();

      final list = snapshot.docs.map((doc) {
        final data = doc.data();
        data['_id'] = doc.id;
        return data;
      }).toList();

      setState(() {
        _apartments = list;
        _loading = false;

        _markers = list
            .where((a) => a['latitude'] != null && a['longitude'] != null)
            .map((a) {
          return Marker(
            markerId: MarkerId(a['_id']),
            position: LatLng(
              (a['latitude'] as num).toDouble(),
              (a['longitude'] as num).toDouble(),
            ),
            infoWindow: InfoWindow(
              title: a['title'],
              snippet: 'MWK ${a['price']} • ${a['bedrooms']} bed',
            ),
          );
        }).toSet();
      });
    } catch (e) {
      debugPrint('Error loading apartments: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load apartments: $e')),
      );
      setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get filtered {
    if (_query.trim().isEmpty) return _apartments;
    final q = _query.toLowerCase();
    return _apartments.where((a) {
      return (a['location'] ?? '').toString().toLowerCase().contains(q) ||
          (a['title'] ?? '').toString().toLowerCase().contains(q) ||
          (a['bedrooms']?.toString() ?? '').contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Apartments'),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.pushNamed(context, '/mybookings'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchApartments,
        color: Colors.blueAccent,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search by area or bedrooms (e.g., Area 18)',
                  prefixIcon: const Icon(Icons.search, color: Colors.blueAccent),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),

            // Apartment List
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: Colors.blueAccent))
                  : filtered.isEmpty
                      ? const Center(child: Text('No available apartments found.'))
                      : ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (context, i) {
                            final a = filtered[i];
                            return GestureDetector(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailsScreen(apartmentId: a['_id']),
                                ),
                              ),
                              child: Card(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                elevation: 3,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12)),
                                child: Row(children: [
                                  if ((a['imageUrl'] ?? '').isNotEmpty)
                                    ClipRRect(
                                      borderRadius: const BorderRadius.horizontal(
                                          left: Radius.circular(12)),
                                      child: Image.network(
                                        a['imageUrl'],
                                        width: 110,
                                        height: 90,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            a['title'] ?? '',
                                            style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black87),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            '${a['location'] ?? ''} • ${a['bedrooms'] ?? ''} bed',
                                            style: const TextStyle(color: Colors.grey),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            'MWK ${a['price'] ?? ''}',
                                            style: const TextStyle(
                                                color: Colors.blueAccent,
                                                fontWeight: FontWeight.bold),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                ]),
                              ),
                            );
                          },
                        ),
            ),

            // Map View at Bottom
            SizedBox(
              height: 200,
              child: GoogleMap(
                initialCameraPosition: const CameraPosition(
                    target: LatLng(-13.9626, 33.7741), zoom: 6),
                markers: _markers,
                onMapCreated: (c) => _mapCtrl = c,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
