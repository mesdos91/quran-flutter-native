import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

final FlutterLocalNotificationsPlugin notificationsPlugin =
    FlutterLocalNotificationsPlugin();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  const initSettings = InitializationSettings(android: androidInit);
  await notificationsPlugin.initialize(initSettings);

  runApp(const QuranNativeApp());
}

class QuranNativeApp extends StatelessWidget {
  const QuranNativeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quran Native',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AudioPlayer _player = AudioPlayer();
  int _lastPage = 1;
  String _prayerInfo = '';

  @override
  void initState() {
    super.initState();
    _loadPrefs();
    _computePrayerTimes();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _lastPage = prefs.getInt('last_page') ?? 1;
    });
  }

  Future<void> _savePage(int page) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_page', page);
    setState(() => _lastPage = page);
  }

  void _computePrayerTimes() {
    final coords = Coordinates(31.5, 34.47);
    final params = CalculationMethod.muslim_world_league.getParameters();
    params.madhab = Madhab.shafi;
    final times = PrayerTimes.today(coords, params);
    setState(() {
      _prayerInfo = 'الفجر: ${times.fajr} | الظهر: ${times.dhuhr} | المغرب: ${times.maghrib}';
    });
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المصحف - الأساسيات')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('آخر صفحة محفوظة: $_lastPage'),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _savePage(_lastPage + 1),
              child: const Text('حفظ الصفحة التالية'),
            ),
            const SizedBox(height: 16),
            Text(_prayerInfo.isEmpty ? 'جاري الحساب...' : _prayerInfo),
          ],
        ),
      ),
    );
  }
}
