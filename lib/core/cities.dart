/// Daftar kota Indonesia beserta koordinat dan offset zona waktunya.
class City {
  final String id;
  final String name;
  final String province;
  final double latitude;
  final double longitude;
  final double timezoneHours;

  const City({
    required this.id,
    required this.name,
    required this.province,
    required this.latitude,
    required this.longitude,
    required this.timezoneHours,
  });

  String get timezoneLabel {
    if (timezoneHours == 7) return 'WIB';
    if (timezoneHours == 8) return 'WITA';
    return 'WIT';
  }
}

const List<City> kCities = [
  City(id: 'jakarta', name: 'Jakarta', province: 'DKI Jakarta', latitude: -6.2088, longitude: 106.8456, timezoneHours: 7),
  City(id: 'tangerang', name: 'Tangerang', province: 'Banten', latitude: -6.1783, longitude: 106.6300, timezoneHours: 7),
  City(id: 'bekasi', name: 'Bekasi', province: 'Jawa Barat', latitude: -6.2383, longitude: 106.9756, timezoneHours: 7),
  City(id: 'depok', name: 'Depok', province: 'Jawa Barat', latitude: -6.4025, longitude: 106.7942, timezoneHours: 7),
  City(id: 'bogor', name: 'Bogor', province: 'Jawa Barat', latitude: -6.5950, longitude: 106.8167, timezoneHours: 7),
  City(id: 'bandung', name: 'Bandung', province: 'Jawa Barat', latitude: -6.9175, longitude: 107.6191, timezoneHours: 7),
  City(id: 'semarang', name: 'Semarang', province: 'Jawa Tengah', latitude: -6.9667, longitude: 110.4167, timezoneHours: 7),
  City(id: 'solo', name: 'Surakarta', province: 'Jawa Tengah', latitude: -7.5755, longitude: 110.8243, timezoneHours: 7),
  City(id: 'yogyakarta', name: 'Yogyakarta', province: 'DI Yogyakarta', latitude: -7.7956, longitude: 110.3695, timezoneHours: 7),
  City(id: 'surabaya', name: 'Surabaya', province: 'Jawa Timur', latitude: -7.2575, longitude: 112.7521, timezoneHours: 7),
  City(id: 'malang', name: 'Malang', province: 'Jawa Timur', latitude: -7.9666, longitude: 112.6326, timezoneHours: 7),
  City(id: 'serang', name: 'Serang', province: 'Banten', latitude: -6.1200, longitude: 106.1503, timezoneHours: 7),
  City(id: 'banda-aceh', name: 'Banda Aceh', province: 'Aceh', latitude: 5.5483, longitude: 95.3238, timezoneHours: 7),
  City(id: 'medan', name: 'Medan', province: 'Sumatera Utara', latitude: 3.5952, longitude: 98.6722, timezoneHours: 7),
  City(id: 'padang', name: 'Padang', province: 'Sumatera Barat', latitude: -0.9471, longitude: 100.4172, timezoneHours: 7),
  City(id: 'pekanbaru', name: 'Pekanbaru', province: 'Riau', latitude: 0.5071, longitude: 101.4478, timezoneHours: 7),
  City(id: 'jambi', name: 'Jambi', province: 'Jambi', latitude: -1.6101, longitude: 103.6131, timezoneHours: 7),
  City(id: 'palembang', name: 'Palembang', province: 'Sumatera Selatan', latitude: -2.9761, longitude: 104.7754, timezoneHours: 7),
  City(id: 'bengkulu', name: 'Bengkulu', province: 'Bengkulu', latitude: -3.7928, longitude: 102.2608, timezoneHours: 7),
  City(id: 'bandar-lampung', name: 'Bandar Lampung', province: 'Lampung', latitude: -5.4292, longitude: 105.2610, timezoneHours: 7),
  City(id: 'pontianak', name: 'Pontianak', province: 'Kalimantan Barat', latitude: -0.0263, longitude: 109.3425, timezoneHours: 7),
  City(id: 'palangkaraya', name: 'Palangka Raya', province: 'Kalimantan Tengah', latitude: -2.2136, longitude: 113.9108, timezoneHours: 7),
  City(id: 'banjarmasin', name: 'Banjarmasin', province: 'Kalimantan Selatan', latitude: -3.3186, longitude: 114.5944, timezoneHours: 8),
  City(id: 'samarinda', name: 'Samarinda', province: 'Kalimantan Timur', latitude: -0.4948, longitude: 117.1436, timezoneHours: 8),
  City(id: 'balikpapan', name: 'Balikpapan', province: 'Kalimantan Timur', latitude: -1.2379, longitude: 116.8529, timezoneHours: 8),
  City(id: 'tarakan', name: 'Tarakan', province: 'Kalimantan Utara', latitude: 3.3273, longitude: 117.5756, timezoneHours: 8),
  City(id: 'denpasar', name: 'Denpasar', province: 'Bali', latitude: -8.6500, longitude: 115.2167, timezoneHours: 8),
  City(id: 'mataram', name: 'Mataram', province: 'Nusa Tenggara Barat', latitude: -8.5833, longitude: 116.1167, timezoneHours: 8),
  City(id: 'kupang', name: 'Kupang', province: 'Nusa Tenggara Timur', latitude: -10.1772, longitude: 123.6070, timezoneHours: 8),
  City(id: 'makassar', name: 'Makassar', province: 'Sulawesi Selatan', latitude: -5.1477, longitude: 119.4327, timezoneHours: 8),
  City(id: 'manado', name: 'Manado', province: 'Sulawesi Utara', latitude: 1.4748, longitude: 124.8421, timezoneHours: 8),
  City(id: 'palu', name: 'Palu', province: 'Sulawesi Tengah', latitude: -0.8917, longitude: 119.8707, timezoneHours: 8),
  City(id: 'kendari', name: 'Kendari', province: 'Sulawesi Tenggara', latitude: -3.9450, longitude: 122.4989, timezoneHours: 8),
  City(id: 'gorontalo', name: 'Gorontalo', province: 'Gorontalo', latitude: 0.5435, longitude: 123.0568, timezoneHours: 8),
  City(id: 'ambon', name: 'Ambon', province: 'Maluku', latitude: -3.6954, longitude: 128.1814, timezoneHours: 9),
  City(id: 'ternate', name: 'Ternate', province: 'Maluku Utara', latitude: 0.7900, longitude: 127.3800, timezoneHours: 9),
  City(id: 'jayapura', name: 'Jayapura', province: 'Papua', latitude: -2.5916, longitude: 140.6690, timezoneHours: 9),
  City(id: 'manokwari', name: 'Manokwari', province: 'Papua Barat', latitude: -0.8615, longitude: 134.0620, timezoneHours: 9),
  City(id: 'batam', name: 'Batam', province: 'Kepulauan Riau', latitude: 1.0456, longitude: 104.0305, timezoneHours: 7),
];

City cityById(String id) {
  for (final city in kCities) {
    if (city.id == id) return city;
  }
  return kCities.first;
}

List<City> searchCities(String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return kCities;
  return kCities
      .where((c) =>
          c.name.toLowerCase().contains(q) ||
          c.province.toLowerCase().contains(q))
      .toList();
}
