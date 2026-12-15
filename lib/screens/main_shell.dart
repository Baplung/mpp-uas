import 'dart:ui';

import 'package:flutter/material.dart';

import '../data/destinations.dart';
import '../models/booking.dart';
import '../models/itinerary.dart';
import '../models/notification_item.dart';
import '../models/review.dart';
import '../models/user.dart';
import '../models/user_location.dart';
import '../models/visit_record.dart';
import '../models/weather.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';
import '../services/review_service.dart';
import '../services/storage_service.dart';
import '../services/weather_service.dart';
import 'explore_page.dart';
import 'history_page.dart';
import 'home_page.dart';
import 'itinerary_page.dart';
import 'profile_page.dart';
import 'saved_page.dart';

class MainShell extends StatefulWidget {
  final int initialIndex;
  final WeatherService? weatherService;
  final ReviewService? reviewService;
  final StorageService? storageService;

  /// Service GPS; bisa diganti versi palsu saat pengujian.
  final LocationService? locationService;

  /// Akun yang sedang login. Null hanya dipakai saat widget diuji terpisah.
  final User? currentUser;

  /// Service autentikasi untuk Edit Profil & Keluar.
  final AuthService? authService;

  /// Dipanggil setelah logout supaya root app kembali ke LoginPage.
  final VoidCallback? onLogout;

  const MainShell({
    super.key,
    this.initialIndex = 0,
    this.weatherService,
    this.reviewService,
    this.storageService,
    this.locationService,
    this.currentUser,
    this.authService,
    this.onLogout,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;

  late final WeatherService _weatherService;
  late final ReviewService _reviewService;
  late final StorageService _storage;
  late final LocationService _locationService =
      widget.locationService ?? LocationService();

  late User? _user = widget.currentUser;

  Map<String, WeatherData> _weather = {};
  Map<String, List<Review>> _reviews = {};
  List<Review> _localReviews = [];
  List<Booking> _bookings = [];
  List<VisitRecord> _visits = [];
  bool _reviewsLoading = true;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _weatherService = widget.weatherService ?? WeatherService();
    _reviewService = widget.reviewService ?? ReviewService();
    _storage = widget.storageService ?? StorageService();
    _bootstrap();
    _syncGpsLocation();
  }

  @override
  void dispose() {
    _weatherService.dispose();
    _reviewService.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    final bookings = await _storage.loadBookings();
    final storedVisits = await _storage.loadVisits();
    final localReviews = await _storage.loadLocalReviews();
    final storedItineraries = await _storage.loadItineraries();
    final visits = storedVisits.isEmpty
        ? StorageService.seededVisits()
        : storedVisits;

    if (!mounted) return;
    setState(() {
      _bookings = bookings;
      _visits = visits;
      _localReviews = localReviews;
      // Agenda baru dipakai jika sudah pernah tersimpan; kalau belum,
      // data contoh di bawah tetap dipakai sebagai isi awal.
      if (storedItineraries.isNotEmpty) {
        _itineraries
          ..clear()
          ..addAll(storedItineraries);
      }
    });

    if (storedVisits.isEmpty) {
      await _storage.saveVisits(visits);
    }
    if (storedItineraries.isEmpty) {
      await _storage.saveItineraries(_itineraries);
    }

    _loadWeather();
    _loadReviews();
  }

  Future<void> _loadWeather() async {
    final weather = await _weatherService.fetchAll(allDestinations);
    if (!mounted) return;
    setState(() => _weather = weather);
  }

  Future<void> _loadReviews() async {
    final results = await Future.wait(
      allDestinations.map(
        (destination) => _reviewService.fetchFor(destination),
      ),
    );
    if (!mounted) return;
    final merged = <String, List<Review>>{};
    for (var i = 0; i < allDestinations.length; i++) {
      final id = allDestinations[i].id;
      final locals = _localReviews
          .where((review) => review.destinationId == id)
          .toList();
      merged[id] = [...locals, ...results[i]];
    }
    setState(() {
      _reviews = merged;
      _reviewsLoading = false;
    });
  }

  void _addReview(Review review) {
    setState(() {
      _localReviews = [review, ..._localReviews];
      _reviews = {
        ..._reviews,
        review.destinationId: [
          review,
          ...(_reviews[review.destinationId] ?? const <Review>[]),
        ],
      };
    });
    _storage.saveLocalReviews(_localReviews);
  }

  void _addBooking(Booking booking) {
    setState(() {
      _bookings = [booking, ..._bookings];
      _itineraries.insert(
        0,
        Itinerary(
          id: 'itin_${booking.id}',
          destinationId: booking.destinationId,
          destinationName: booking.destinationName,
          destinationImage: booking.destinationImage,
          location: booking.location,
          visitDate: booking.visitDate,
          visitTime: '08:00 WIB',
          estimatedBudget: booking.total,
          notes: 'Booking untuk ${booking.pax} orang via LokaTrip.',
        ),
      );
      _notifications.insert(
        0,
        NotificationItem(
          id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Booking Berhasil',
          message:
              '${booking.destinationName} untuk ${booking.pax} orang pada '
              '${booking.visitDate.day}/${booking.visitDate.month}/${booking.visitDate.year} '
              'telah masuk ke Rencana Wisata.',
          timestamp: DateTime.now(),
          type: NotificationType.schedule,
          isRead: false,
        ),
      );
    });
    _storage.saveBookings(_bookings);
    _storage.saveItineraries(_itineraries);
  }

  final Set<String> _savedIds = {'bromo', 'raja_ampat'};
  UserLocation _userLocation = availableLocations.first; // Malang UIN default

  // Data Dinamis Itinerary (Rencana Wisata)
  final List<Itinerary> _itineraries = [
    Itinerary(
      id: 'itin_1',
      destinationId: 'bromo',
      destinationName: 'Taman Nasional Bromo Tengger Semeru',
      destinationImage: 'assets/images/bromo_choice.jpg',
      location: 'Probolinggo, Jawa Timur',
      visitDate: DateTime.now().add(const Duration(days: 3)),
      visitTime: '04:30 WIB',
      estimatedBudget: 350000,
      notes:
          'Sewa jeep sunrise di Penanjakan 1, bawa jaket tebal & masker kawah.',
      isCompleted: false,
    ),
    Itinerary(
      id: 'itin_2',
      destinationId: 'gudeg',
      destinationName: 'Gudeg Yu Djum Wijilan',
      destinationImage: 'assets/images/kuliner.jpg',
      location: 'Yogyakarta',
      visitDate: DateTime.now().add(const Duration(days: 10)),
      visitTime: '12:00 WIB',
      estimatedBudget: 75000,
      notes:
          'Makan siang bareng keluarga, bungkus paket besek untuk oleh-oleh.',
      isCompleted: true,
    ),
  ];

  // Data Notifikasi Dinamis (Cuaca & Pengingat Jadwal)
  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: 'notif_1',
      title: 'Prakiraan Cuaca Bromo Dingin & Berkabut',
      message: 'Suhu puncak Bromo terpantau 12°C dengan kabut tebal pagi hari. Disarankan menyiapkan jaket windbreaker dan syal.',
      timestamp: DateTime.now().subtract(const Duration(minutes: 25)),
      type: NotificationType.weather,
      isRead: false,
    ),
    NotificationItem(
      id: 'notif_2',
      title: 'Pengingat Jadwal Tour Bromo',
      message: 'Jadwal keberangkatan ke Bromo tersisa 3 hari lagi. Pastikan akomodasi jeep dan tiket TNBTS sudah siap.',
      timestamp: DateTime.now().subtract(const Duration(hours: 3)),
      type: NotificationType.schedule,
      isRead: false,
    ),
    NotificationItem(
      id: 'notif_3',
      title: 'Pembaruan Lokasi GPS Aktif',
      message: 'Lokasi berhasil disinkronkan dengan koordinat Malang (UIN Maliki). Jarak semua destinasi telah disesuaikan otomatis.',
      timestamp: DateTime.now().subtract(const Duration(hours: 8)),
      type: NotificationType.info,
      isRead: true,
    ),
  ];

  void _toggleSaved(String id) {
    setState(() {
      if (_savedIds.contains(id)) {
        _savedIds.remove(id);
      } else {
        _savedIds.add(id);
      }
    });
  }

  bool _isSaved(String id) => _savedIds.contains(id);

  void _updateUserLocation(UserLocation newLocation) {
    setState(() {
      _userLocation = newLocation;
      _notifications.insert(
        0,
        NotificationItem(
          id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Lokasi Berubah ke ${newLocation.name}',
          message:
              'Perhitungan jarak real-time kini menggunakan titik koordinat ${newLocation.label}.',
          timestamp: DateTime.now(),
          type: NotificationType.info,
          isRead: false,
        ),
      );
    });
  }

  /// Sinkronisasi GPS otomatis saat app dibuka, tetapi hanya jika izin lokasi
  /// sudah pernah diberikan. Jadi tidak ada dialog izin mendadak bagi
  /// pengguna baru; mereka bisa memicunya lewat tombol "Ubah".
  Future<void> _syncGpsLocation() async {
    try {
      if (!await _locationService.hasPermission()) return;

      final location = await _locationService.getCurrentLocation();
      if (!mounted) return;

      final samePoint =
          location.latitude == _userLocation.latitude &&
          location.longitude == _userLocation.longitude;
      if (samePoint) return;

      _updateUserLocation(location);
    } on LocationException {
      // Diamkan: pengguna tetap bisa memilih lokasi manual.
    } catch (_) {
      // GPS tidak tersedia (mis. di test) -> abaikan.
    }
  }

  void _addItinerary(Itinerary newItin) {
    setState(() {
      _itineraries.insert(0, newItin);
      _notifications.insert(
        0,
        NotificationItem(
          id: 'notif_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Agenda Baru Terdaftar',
          message:
              'Jadwal kunjungan ke ${newItin.destinationName} pada ${newItin.formattedDate} berhasil ditambahkan.',
          timestamp: DateTime.now(),
          type: NotificationType.schedule,
          isRead: false,
        ),
      );
    });
    _storage.saveItineraries(_itineraries);
  }

  void _deleteItinerary(String id) {
    setState(() {
      _itineraries.removeWhere((item) => item.id == id);
    });
    _storage.saveItineraries(_itineraries);
  }

  void _toggleCompleteItinerary(String id) {
    setState(() {
      final index = _itineraries.indexWhere((item) => item.id == id);
      if (index != -1) {
        _itineraries[index].isCompleted = !_itineraries[index].isCompleted;
      }
    });
    _storage.saveItineraries(_itineraries);
  }

  void _markAllNotificationsRead() {
    setState(() {
      for (final n in _notifications) {
        n.isRead = true;
      }
    });
  }

  void _clearAllNotifications() {
    setState(() {
      _notifications.clear();
    });
  }

  /// Membuka halaman profil dari avatar di Beranda.
  void _openProfile() {
    final user = _user;
    final auth = widget.authService;
    if (user == null || auth == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProfilePage(
          authService: auth,
          user: user,
          onProfileUpdated: (updated) {
            if (!mounted) return;
            setState(() => _user = updated);
          },
          onLogout: () => widget.onLogout?.call(),
          onOpenTab: (index) {
            if (!mounted) return;
            setState(() => _currentIndex = index);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomePage(
            onToggleSaved: _toggleSaved,
            isSaved: _isSaved,
            userLocation: _userLocation,
            onSelectLocation: _updateUserLocation,
            notifications: _notifications,
            onMarkAllNotificationsAsRead: _markAllNotificationsRead,
            onClearAllNotifications: _clearAllNotifications,
            onAddItinerary: _addItinerary,
            onNavigateToExplore: () => setState(() => _currentIndex = 1),
            weatherByDestination: _weather,
            reviewsByDestination: _reviews,
            reviewsLoading: _reviewsLoading,
            onAddReview: _addReview,
            onBook: _addBooking,
            visits: _visits,
            userName: _user?.name,
            onOpenProfile: _user == null ? null : _openProfile,
            locationService: _locationService,
          ),
          ExplorePage(
            onToggleSaved: _toggleSaved,
            isSaved: _isSaved,
            userLocation: _userLocation,
            onAddItinerary: _addItinerary,
            weatherByDestination: _weather,
            reviewsByDestination: _reviews,
            reviewsLoading: _reviewsLoading,
            onAddReview: _addReview,
            onBook: _addBooking,
            visits: _visits,
          ),
          ItineraryPage(
            itineraries: _itineraries,
            userLocation: _userLocation,
            onSelectLocation: _updateUserLocation,
            onAddItinerary: _addItinerary,
            onDeleteItinerary: _deleteItinerary,
            onToggleComplete: _toggleCompleteItinerary,
          ),
          HistoryPage(
            bookings: _bookings,
            visits: _visits,
            userLocation: _userLocation,
            onBook: _addBooking,
          ),
          SavedPage(
            savedIds: _savedIds,
            onToggleSaved: _toggleSaved,
            isSaved: _isSaved,
            userLocation: _userLocation,
            onAddItinerary: _addItinerary,
            weatherByDestination: _weather,
            reviewsByDestination: _reviews,
            reviewsLoading: _reviewsLoading,
            onAddReview: _addReview,
            onBook: _addBooking,
            visits: _visits,
          ),
        ],
      ),
      bottomNavigationBar: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItem(
                    icon: Icons.home_rounded,
                    label: 'Beranda',
                    isActive: _currentIndex == 0,
                    onTap: () => setState(() => _currentIndex = 0),
                  ),
                  _NavItem(
                    icon: Icons.explore_outlined,
                    label: 'Eksplorasi',
                    isActive: _currentIndex == 1,
                    onTap: () => setState(() => _currentIndex = 1),
                  ),
                  _NavItem(
                    icon: Icons.calendar_month_rounded,
                    label: 'Jadwal',
                    isActive: _currentIndex == 2,
                    badgeCount: _itineraries
                        .where((i) => !i.isCompleted)
                        .length,
                    onTap: () => setState(() => _currentIndex = 2),
                  ),
                  _NavItem(
                    icon: Icons.history_rounded,
                    label: 'Riwayat',
                    isActive: _currentIndex == 3,
                    badgeCount: _bookings
                        .where((booking) => booking.isUpcoming)
                        .length,
                    onTap: () => setState(() => _currentIndex = 3),
                  ),
                  _NavItem(
                    icon: Icons.bookmark_outline_rounded,
                    label: 'Tersimpan',
                    isActive: _currentIndex == 4,
                    badgeCount: _savedIds.length,
                    onTap: () => setState(() => _currentIndex = 4),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final int? badgeCount;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    this.badgeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(
                    horizontal: isActive ? 16 : 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? const Color(0xFFEEF2FF)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    icon,
                    size: 22,
                    color: isActive
                        ? const Color(0xFF4225D0)
                        : const Color(0xFF787587),
                  ),
                ),
                if (badgeCount != null && badgeCount! > 0)
                  Positioned(
                    top: 2,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Color(0xFF5B46E8),
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 14,
                        minHeight: 14,
                      ),
                      child: Center(
                        child: Text(
                          '$badgeCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                color: isActive
                    ? const Color(0xFF4225D0)
                    : const Color(0xFF787587),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
