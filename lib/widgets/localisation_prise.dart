import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocalisationPrise extends StatefulWidget {
  final void Function(double lat, double lng, String adresse) onLocalisationSelectionnee;

  const LocalisationPrise({super.key, required this.onLocalisationSelectionnee});

  @override
  State<LocalisationPrise> createState() => _LocalisationPriseState();
}

class _LocalisationPriseState extends State<LocalisationPrise> {
  bool _estEnCours = false;
  String? _adresseApercu;

  Future<void> _obtenirPosition() async {
    bool serviceActif;
    LocationPermission permission;

    setState(() {
      _estEnCours = true;
    });

    try {
      serviceActif = await Geolocator.isLocationServiceEnabled();
      if (!serviceActif) {
        throw 'Le service de localisation est désactivé.';
      }

      permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Permissions de localisation refusées.';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw 'Permissions de localisation refusées définitivement.';
      }

      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      String adresseGeneree = "Localisation obtenue";
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        adresseGeneree = "${place.street}, ${place.locality}, ${place.country}";
      }

      setState(() {
        _adresseApercu = adresseGeneree;
        _estEnCours = false;
      });

      widget.onLocalisationSelectionnee(
        position.latitude,
        position.longitude,
        adresseGeneree,
      );
    } catch (erreur) {
      setState(() {
        _estEnCours = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(erreur.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 100,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(width: 1, color: Colors.grey.shade400),
            borderRadius: BorderRadius.circular(8),
          ),
          child: _estEnCours
              ? const CircularProgressIndicator()
              : Text(
                  _adresseApercu ?? 'Aucune localisation sélectionnée',
                  textAlign: TextAlign.center,
                ),
        ),
        const SizedBox(height: 10),
        ElevatedButton.icon(
          onPressed: _estEnCours ? null : _obtenirPosition,
          icon: const Icon(Icons.location_on),
          label: const Text('Obtenir la position actuelle'),
        ),
      ],
    );
  }
}