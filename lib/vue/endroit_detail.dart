import 'package:flutter/material.dart';
import '../modele/endroit.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class EndroitDetail extends StatelessWidget {
  final Endroit endroit;

  const EndroitDetail({super.key, required this.endroit});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(endroit.nom),
      ),
      body: Stack(
        children: [
          // Si l'endroit a des coordonnées GPS, on affiche Google Maps
          if (endroit.latitude != null && endroit.longitude != null)
            GoogleMap(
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
            )
          else
            const Center(
              child: Text(
                'Aucune position géographique pour cet endroit.',
                style: TextStyle(fontSize: 16),
              ),
            ),
          
          // Vignette de la photo superposée en haut de l'écran
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 40,
                      backgroundImage: FileImage(endroit.image),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      endroit.nom,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (endroit.adresse != null) ...[
                      const SizedBox(height: 5),
                      Text(
                        endroit.adresse!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}