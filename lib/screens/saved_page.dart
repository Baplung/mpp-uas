import 'package:flutter/material.dart';

import '../data/destinations.dart';
import '../models/booking.dart';
import '../models/itinerary.dart';
import '../models/review.dart';
import '../models/user_location.dart';
import '../models/visit_record.dart';
import '../models/weather.dart';
import '../widgets/destination_card.dart';
import 'detail_page.dart';

class SavedPage extends StatelessWidget {
  final Set<String> savedIds;
  final void Function(String) onToggleSaved;
  final bool Function(String) isSaved;
  final UserLocation userLocation;
  final void Function(Itinerary)? onAddItinerary;
  final Map<String, WeatherData> weatherByDestination;
  final Map<String, List<Review>> reviewsByDestination;
  final bool reviewsLoading;
  final ValueChanged<Review>? onAddReview;
  final ValueChanged<Booking>? onBook;
  final List<VisitRecord> visits;

  const SavedPage({
    super.key,
    required this.savedIds,
    required this.onToggleSaved,
    required this.isSaved,
    required this.userLocation,
    this.onAddItinerary,
    this.weatherByDestination = const {},
    this.reviewsByDestination = const {},
    this.reviewsLoading = false,
    this.onAddReview,
    this.onBook,
    this.visits = const [],
  });

  @override
  Widget build(BuildContext context) {
    final savedDestinations = allDestinations
        .where((d) => savedIds.contains(d.id))
        .toList();

    return SafeArea(
      child: savedDestinations.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bookmark_border_rounded,
                    size: 72,
                    color: const Color(0xFF787587).withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Belum ada yang disimpan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF111C2D),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Ketuk ikon bookmark pada destinasi\nuntuk menyimpannya di sini',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Color(0xFF787587)),
                  ),
                ],
              ),
            )
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tersimpan',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF111C2D),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${savedDestinations.length} destinasi disimpan',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF474555),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final dest = savedDestinations[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: DestinationCard(
                          destination: dest,
                          userLocation: userLocation,
                          isSaved: true,
                          weather: weatherByDestination[dest.id],
                          onToggleSaved: () => onToggleSaved(dest.id),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailPage(
                                  destination: dest,
                                  userLocation: userLocation,
                                  isSaved: isSaved(dest.id),
                                  onToggleSaved: () => onToggleSaved(dest.id),
                                  onAddItinerary: onAddItinerary,
                                  weather: weatherByDestination[dest.id],
                                  initialReviews:
                                      reviewsByDestination[dest.id] ?? const [],
                                  reviewsLoading: reviewsLoading,
                                  onAddReview: onAddReview,
                                  onBook: onBook,
                                  visits: visits,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    }, childCount: savedDestinations.length),
                  ),
                ),
              ],
            ),
    );
  }
}
