import 'package:flutter/material.dart';

class MotoFicheTile extends StatelessWidget {
  const MotoFicheTile({super.key, required this.moto, this.onSupprimer});

  final Map<String, dynamic> moto;
  final VoidCallback? onSupprimer;

  static const champs = {
    'type': 'Catégorie',
    'displacement': 'Cylindrée',
    'engine': 'Moteur',
    'power': 'Puissance',
    'torque': 'Couple',
    'gearbox': 'Boîte de vitesses',
    'total_weight': 'Poids',
    'seat_height': 'Hauteur de selle',
    'fuel_capacity': 'Réservoir',
  };

  @override
  Widget build(BuildContext context) => ExpansionTile(
    leading: onSupprimer == null
        ? null
        : IconButton(
            tooltip: 'Supprimer du garage',
            onPressed: onSupprimer,
            icon: const Icon(Icons.delete_outline),
          ),
    title: Text('${moto['make'] ?? ''} ${moto['model'] ?? ''}'.trim()),
    subtitle: Text('Année : ${moto['year'] ?? 'non renseignée'}'),
    children: [
      for (final champ in champs.entries)
        ListTile(
          dense: true,
          title: Text(champ.value),
          subtitle: Text(
            '${moto[champ.key] ?? ''}'.trim().isEmpty ? 'Non renseigné' : '${moto[champ.key]}',
          ),
        ),
    ],
  );
}
