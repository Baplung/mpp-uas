import 'package:flutter/material.dart';

import '../data/destinations.dart';
import '../models/user.dart';
import '../models/user_location.dart';
import '../screens/detail_page.dart';
import '../screens/login_page.dart';
import '../screens/main_shell.dart';
import '../services/auth_service.dart';
import '../services/review_service.dart';
import '../services/weather_service.dart';

/// Root aplikasi.
///
/// Alur: splash singkat -> cek session -> LoginPage (belum masuk) atau
/// MainShell (sudah masuk). Session disimpan oleh [AuthService] sehingga
/// aplikasi otomatis login saat dibuka kembali.
class LokaTripApp extends StatefulWidget {
  final int initialIndex;
  final AuthService? authService;
  final WeatherService? weatherService;
  final ReviewService? reviewService;

  const LokaTripApp({
    super.key,
    this.initialIndex = 0,
    this.authService,
    this.weatherService,
    this.reviewService,
  });

  @override
  State<LokaTripApp> createState() => _LokaTripAppState();
}

class _LokaTripAppState extends State<LokaTripApp> {
  late final AuthService _auth = widget.authService ?? AuthService();

  User? _user;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    await _auth.ensureSeedUser();
    final user = await _auth.restoreSession();
    if (!mounted) return;
    setState(() {
      _user = user;
      _loading = false;
    });
  }

  void _handleLoggedIn(User user) {
    setState(() => _user = user);
  }

  void _handleLogout() {
    setState(() => _user = null);
  }

  ThemeData _buildTheme() {
    return ThemeData(
      scaffoldBackgroundColor: const Color(0xFFF9F9FF),
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF5B46E8),
        primary: const Color(0xFF5B46E8),
        surface: const Color(0xFFF9F9FF),
      ),
      fontFamily: 'Segoe UI',
      useMaterial3: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    int startTab = widget.initialIndex;
    String? detailId;
    try {
      final tabParam = Uri.base.queryParameters['tab'];
      if (tabParam != null) {
        startTab = int.tryParse(tabParam) ?? widget.initialIndex;
      }
      detailId = Uri.base.queryParameters['detail'];
    } catch (_) {}

    final user = _user;

    Widget home;
    if (_loading) {
      home = const _SplashView();
    } else if (user == null) {
      home = LoginPage(authService: _auth, onLoggedIn: _handleLoggedIn);
    } else if (detailId != null) {
      // Deep link demo web: ?tab=3&detail=bromo (diproses setelah login).
      final dest = allDestinations.firstWhere(
        (d) => d.id == detailId,
        orElse: () => allDestinations.first,
      );
      home = DetailPage(
        destination: dest,
        userLocation: availableLocations.first,
        isSaved: true,
        onToggleSaved: () {},
      );
    } else {
      home = MainShell(
        key: ValueKey(user.id),
        initialIndex: startTab,
        currentUser: user,
        authService: _auth,
        onLogout: _handleLogout,
        weatherService: widget.weatherService,
        reviewService: widget.reviewService,
      );
    }

    return MaterialApp(
      title: 'LokaTrip',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: home,
    );
  }
}

/// Tampilan sementara selama session dibaca dari penyimpanan lokal.
class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF9F9FF),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.travel_explore_rounded,
              size: 56,
              color: Color(0xFF5B46E8),
            ),
            SizedBox(height: 12),
            Text(
              'LokaTrip',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111C2D),
              ),
            ),
            SizedBox(height: 20),
            SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
          ],
        ),
      ),
    );
  }
}
