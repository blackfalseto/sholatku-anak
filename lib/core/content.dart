/// Tips singkat untuk anak, sumber hadits yang masyhur.
const List<Map<String, String>> kTips = [
  {
    'emoji': '🕌',
    'text': 'Sholat itu tiang agama. Kalau tiangnya kuat, rumah kita kokoh!',
    'source': 'Hadits riwayat Baihaqi',
  },
  {
    'emoji': '🛡️',
    'text': 'Puasa itu perisai. Puasa melatih kita sabar menahan diri.',
    'source': 'HR. Bukhari & Muslim',
  },
  {
    'emoji': '🌱',
    'text': 'Amal yang paling dicintai Allah adalah yang dilakukan terus-menerus, walau sedikit.',
    'source': 'HR. Bukhari & Muslim',
  },
  {
    'emoji': '✨',
    'text': 'Bersih itu sebagian dari iman. Yuk, wudhu sebelum sholat!',
    'source': 'HR. Muslim',
  },
  {
    'emoji': '😊',
    'text': 'Senyummu kepada saudaramu adalah sedekah.',
    'source': 'HR. Tirmidzi',
  },
  {
    'emoji': '🍽️',
    'text': 'Sebelum makan baca Bismillah, setelah makan baca Alhamdulillah.',
    'source': 'Adab makan dalam Islam',
  },
];

Map<String, String> tipForDay(DateTime date) =>
    kTips[date.difference(DateTime(2020)).inDays.abs() % kTips.length];
