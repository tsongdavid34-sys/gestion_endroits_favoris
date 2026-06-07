import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import 'package:sqflite/sqflite.dart' as sql;
import 'package:path/path.dart' as path;
import '../modele/endroit.dart';

class EndroitsNotifier extends Notifier<List<Endroit>> {
  
  Future<sql.Database> _obtenirBaseDeDonnees() async {
    final dbPath = await sql.getDatabasesPath();
    return sql.openDatabase(
      path.join(dbPath, 'endroits.db'),
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE endroits(id TEXT PRIMARY KEY, nom TEXT, image TEXT, latitude REAL, longitude REAL, adresse TEXT)',
        );
      },
      version: 1,
    );
  }

  @override
  List<Endroit> build() {
    _chargerEndroits();
    return [];
  }

  Future<void> _chargerEndroits() async {
    final db = await _obtenirBaseDeDonnees();
    final donnees = await db.query('endroits');
    
    final listeChargee = donnees.map((ligne) {
      return Endroit(
        id: ligne['id'] as String,
        nom: ligne['nom'] as String,
        image: File(ligne['image'] as String),
        latitude: ligne['latitude'] as double?,
        longitude: ligne['longitude'] as double?,
        adresse: ligne['adresse'] as String?,
      );
    }).toList();

    state = listeChargee;
  }

  Future<void> ajouterEndroit(String nom, File image, double? latitude, double? longitude, String? adresse) async {
    final nouvelEndroit = Endroit(
      nom: nom,
      image: image,
      latitude: latitude,
      longitude: longitude,
      adresse: adresse,
    );

    final db = await _obtenirBaseDeDonnees();
    await db.insert('endroits', {
      'id': nouvelEndroit.id,
      'nom': nouvelEndroit.nom,
      'image': nouvelEndroit.image.path,
      'latitude': nouvelEndroit.latitude,
      'longitude': nouvelEndroit.longitude,
      'adresse': nouvelEndroit.adresse,
    });

    state = [nouvelEndroit, ...state];
  }

  Future<void> supprimerEndroit(String id) async {
    final db = await _obtenirBaseDeDonnees();
    await db.delete(
      'endroits',
      where: 'id = ?',
      whereArgs: [id],
    );

    state = state.where((endroit) => endroit.id != id).toList();
  }
}

final endroitsProvider = NotifierProvider<EndroitsNotifier, List<Endroit>>(() {
  return EndroitsNotifier();
});