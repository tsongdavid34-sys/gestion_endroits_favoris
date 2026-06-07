import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../modele/endroit.dart';
import '../providers/endroits_provider.dart';
import '../vue/endroit_detail.dart';

class EndroitsList extends ConsumerWidget {
  final List<Endroit> endroits;

  const EndroitsList({super.key, required this.endroits});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (endroits.isEmpty) {
      return const Center(
        child: Text('Aucun endroit ajouté pour le moment.'),
      );
    }

    return ListView.builder(
      itemCount: endroits.length,
      itemBuilder: (ctx, index) {
        final endroit = endroits[index];
        return Dismissible(
          key: ValueKey(endroit.id),
          background: Container(
            color: Colors.red.shade700,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          direction: DismissDirection.endToStart,
          onDismissed: (direction) {
            ref.read(endroitsProvider.notifier).supprimerEndroit(endroit.id);
          },
          child: ListTile(
            leading: CircleAvatar(
              radius: 24,
              backgroundImage: FileImage(endroit.image),
            ),
            title: Text(endroit.nom),
            subtitle: Text(endroit.adresse ?? 'Pas d\'adresse'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (ctx) => EndroitDetail(endroit: endroit),
                ),
              );
            },
          ),
        );
      },
    );
  }
}