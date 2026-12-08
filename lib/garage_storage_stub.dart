List<Map<String, dynamic>> _garage = [];

Future<List<Map<String, dynamic>>> chargerGarage() async =>
    _garage.map((moto) => Map<String, dynamic>.from(moto)).toList();

Future<void> enregistrerGarage(List<Map<String, dynamic>> motos) async {
  _garage = motos.map((moto) => Map<String, dynamic>.from(moto)).toList();
}
