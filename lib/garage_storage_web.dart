import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:web/web.dart' as web;

const _cleGarage = 'motoscan.garage.v1';
const _cleIdentifiant = 'motoscan.garage.id.v1';
const _utiliserBlobs = bool.fromEnvironment('USE_NETLIFY_FUNCTIONS');

Future<List<Map<String, dynamic>>> chargerGarage() async {
  if (_utiliserBlobs) {
    final id = _identifiantGarage();
    final reponse = await http.get(_uriGarage(id)).timeout(const Duration(seconds: 15));
    if (reponse.statusCode != 200) {
      throw Exception('Netlify Blobs : lecture du garage refusée (${reponse.statusCode}).');
    }

    final donnees = jsonDecode(reponse.body);
    if (donnees is! Map || donnees['motos'] is! List || donnees['initialized'] is! bool) {
      throw const FormatException('Le garage Netlify est illisible.');
    }
    final motos = _decoderMotos(donnees['motos']);
    if (donnees['initialized'] == true) return motos;

    final ancienGarage = web.window.localStorage.getItem(_cleGarage);
    if (ancienGarage == null || ancienGarage.isEmpty) return motos;
    final motosLocales = _decoderMotos(jsonDecode(ancienGarage));
    await enregistrerGarage(motosLocales);
    web.window.localStorage.removeItem(_cleGarage);
    return motosLocales;
  }

  final valeur = web.window.localStorage.getItem(_cleGarage);
  if (valeur == null || valeur.isEmpty) return [];
  return _decoderMotos(jsonDecode(valeur));
}

Future<void> enregistrerGarage(List<Map<String, dynamic>> motos) async {
  if (_utiliserBlobs) {
    final reponse = await http
        .put(
          _uriGarage(_identifiantGarage()),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'motos': motos}),
        )
        .timeout(const Duration(seconds: 15));
    if (reponse.statusCode != 200) {
      throw Exception('Netlify Blobs : enregistrement du garage refusé (${reponse.statusCode}).');
    }
    return;
  }
  web.window.localStorage.setItem(_cleGarage, jsonEncode(motos));
}

String _identifiantGarage() {
  final existant = web.window.localStorage.getItem(_cleIdentifiant);
  if (existant != null && RegExp(r'^[a-f0-9]{32}$').hasMatch(existant)) return existant;

  final aleatoire = Random.secure();
  final identifiant = List<int>.generate(
    16,
    (_) => aleatoire.nextInt(256),
  ).map((octet) => octet.toRadixString(16).padLeft(2, '0')).join();
  web.window.localStorage.setItem(_cleIdentifiant, identifiant);
  return identifiant;
}

Uri _uriGarage(String identifiant) =>
    Uri.base.resolve('/.netlify/functions/garage').replace(queryParameters: {'id': identifiant});

List<Map<String, dynamic>> _decoderMotos(Object? valeur) {
  if (valeur is! List || valeur.any((moto) => moto is! Map)) {
    throw const FormatException('Le garage enregistré est illisible.');
  }
  return valeur.map((moto) => Map<String, dynamic>.from(moto as Map)).toList();
}
