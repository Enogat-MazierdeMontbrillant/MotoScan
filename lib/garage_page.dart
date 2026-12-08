import 'package:flutter/material.dart';
import 'garage_storage.dart';
import 'moto_fiche_tile.dart';

class GaragePage extends StatefulWidget {
  const GaragePage({super.key});

  @override
  State<GaragePage> createState() => _GaragePageState();
}

class _GaragePageState extends State<GaragePage> {
  List<Map<String, dynamic>> motos = [];
  bool chargement = true;
  String erreur = '';

  @override
  void initState() {
    super.initState();
    charger();
  }

  Future<void> charger() async {
    try {
      final garage = await chargerGarage();
      if (!mounted) return;
      setState(() {
        motos = garage;
        chargement = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        erreur = 'Impossible de lire le garage : $e';
        chargement = false;
      });
    }
  }

  Future<void> supprimer(int index) async {
    final confirmer = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer cette moto ?'),
        content: Text('${motos[index]['make'] ?? ''} ${motos[index]['model'] ?? ''}'.trim()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmer != true) return;

    final garage = List<Map<String, dynamic>>.from(motos)..removeAt(index);
    try {
      await enregistrerGarage(garage);
      if (mounted) setState(() => motos = garage);
    } catch (e) {
      if (mounted) setState(() => erreur = 'Impossible de supprimer cette moto : $e');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mon garage')),
    body: chargement
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Vos motos enregistrées restent disponibles hors connexion sur cet appareil.',
              ),
              if (erreur.isNotEmpty) ...[
                const SizedBox(height: 12),
                Semantics(liveRegion: true, child: Text(erreur)),
              ],
              if (motos.isEmpty && erreur.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Text('Aucune moto dans le garage. Scannez une moto pour l’ajouter.'),
                ),
              for (var index = 0; index < motos.length; index++)
                MotoFicheTile(moto: motos[index], onSupprimer: () => supprimer(index)),
            ],
          ),
  );
}
