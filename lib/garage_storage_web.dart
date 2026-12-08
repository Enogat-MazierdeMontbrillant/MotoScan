import 'dart:convert';
import 'package:web/web.dart' as web;

const _cleGarage = 'motoscan.garage.v1';

Future<List<Map<String, dynamic>>> chargerGarage() async {
  final valeur = web.window.localStorage.getItem(_cleGarage);
  if (valeur == null || valeur.isEmpty) return [];
  final decoded = jsonDecode(valeur);
  if (decoded is! List || decoded.any((moto) => moto is! Map)) {
    throw const FormatException('Le garage enregistré est illisible.');
  }
  return decoded.map((moto) => Map<String, dynamic>.from(moto as Map)).toList();
}

Future<void> enregistrerGarage(List<Map<String, dynamic>> motos) async {
  web.window.localStorage.setItem(_cleGarage, jsonEncode(motos));
}
