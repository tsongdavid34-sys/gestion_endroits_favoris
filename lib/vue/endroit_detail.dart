import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../modele/endroit.dart';

class EndroitDetail extends StatelessWidget {
  final Endroit endroit;

  const EndroitDetail({super.key, required this.endroit});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(endroit.nom),
      ),
      body: Column(
        children: [
          Image.file(
            endroit.image,
            fit: BoxFit.cover,
            width: double.infinity,
            height: 250,
          ),
          const SizedBox(height: 16),
          if (endroit.adresse != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                endroit.adresse!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
          const SizedBox(height: 16),
          if (endroit.aLocalisation)
            Expanded(
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(endroit.latitude!, endroit.longitude!),
                  zoom: 16,
                ),
                markers: {
                  Marker(
                    markerId: const MarkerId('position_endroit'),
                    position: LatLng(endroit.latitude!, endroit.longitude!),
                  ),
                },
              ),
            )
          else
            const Expanded(
              child: Center(
                child: Text('Aucune donnée géographique disponible.'),
              ),
            ),
        ],
      ),
    );
  }
}