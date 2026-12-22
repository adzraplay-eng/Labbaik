import '../domain/tasbih.dart';

/// The six dhikr of the tasbih, in the order of the owner's reference video.
/// The Arabic is waiting for the PAI teacher's check.
const List<Dhikr> tasbihDhikr = [
  Dhikr(
    id: 'subhanallah',
    name: 'SubhanAllah',
    arabic: 'سُبْحَانَ ٱللَّٰهِ',
    translation: 'Glory be to Allah',
    defaultTarget: 33,
    scene: TasbihScene.hands,
  ),
  Dhikr(
    id: 'alhamdulillah',
    name: 'Alhamdulillah',
    arabic: 'ٱلْحَمْدُ لِلَّٰهِ',
    translation: 'All praise is due to Allah',
    defaultTarget: 33,
    scene: TasbihScene.garden,
  ),
  Dhikr(
    id: 'allahuakbar',
    name: 'Allahu Akbar',
    arabic: 'ٱللَّٰهُ أَكْبَرُ',
    translation: 'Allah is the Greatest',
    defaultTarget: 34,
    scene: TasbihScene.lanterns,
  ),
  Dhikr(
    id: 'astaghfirullah',
    name: 'Astaghfirullah',
    arabic: 'أَسْتَغْفِرُ ٱللَّٰهَ',
    translation: 'I seek forgiveness from Allah',
    defaultTarget: 100,
    scene: TasbihScene.heart,
  ),
  Dhikr(
    id: 'tahlil',
    name: 'La ilaha illa Allah',
    arabic: 'لَا إِلَٰهَ إِلَّا ٱللَّٰهُ',
    translation: 'There is no god but Allah',
    defaultTarget: 100,
    scene: TasbihScene.moon,
  ),
  Dhikr(
    id: 'salawat',
    name: 'Salawat',
    arabic: 'ٱللَّٰهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ',
    translation: 'O Allah, send blessings upon Muhammad ﷺ',
    defaultTarget: 100,
    scene: TasbihScene.madinah,
  ),
];

/// "After prayer": SubhanAllah 33, Alhamdulillah 33, Allahu Akbar 34.
/// The numbers are the targets of the first three dhikr above.
const List<int> afterPrayerTargets = [33, 33, 34];

const List<int> targetPresets = [33, 34, 99, 100, 500, 1000];
