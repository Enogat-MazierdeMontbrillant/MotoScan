import 'garage_storage_stub.dart'
    if (dart.library.js_interop) 'garage_storage_web.dart'
    as platform;

Future<List<Map<String, dynamic>>> chargerGarage() => platform.chargerGarage();

Future<void> enregistrerGarage(List<Map<String, dynamic>> motos) =>
    platform.enregistrerGarage(motos);
