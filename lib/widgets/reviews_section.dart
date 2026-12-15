import 'package:flutter/material.dart';

import '../models/destination.dart';
import '../models/review.dart';
import '../utils/formatters.dart';

/// Section ulasan destinasi: ringkasan rating, daftar ulasan (API/komunitas),
/// dan form untuk menulis ulasan sendiri.
class ReviewsSection extends StatefulWidget {
  final Destination destination;
  final List<Review> initialReviews;
  final bool isLoading;
  final ValueChanged<Review>? onAddReview;

  const ReviewsSection({
    super.key,
    required this.destination,
    this.initialReviews = const [],
    this.isLoading = false,
    this.onAddReview,
  });

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> {
  late List<Review> _reviews;

  @override
  void initState() {
    super.initState();
    _reviews = List.of(widget.initialReviews);
  }

  @override
  void didUpdateWidget(covariant ReviewsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_reviews.isEmpty && widget.initialReviews.isNotEmpty) {
      _reviews = List.of(widget.initialReviews);
    }
  }

  double get _averageRating {
    if (_reviews.isEmpty) return widget.destination.rating;
    final total = _reviews.fold<int>(0, (sum, review) => sum + review.rating);
    return total / _reviews.length;
  }

  bool get _hasRemoteReviews => _reviews.any((review) => !review.isLocal);

  Future<void> _openWriteReview() async {
    var rating = 5;
    final controller = TextEditingController();

    final submitted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Container(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tulis Ulasanmu',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF111C2D),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.destination.fullName,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF787587),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      for (var i = 1; i <= 5; i++)
                        IconButton(
                          onPressed: () => setSheetState(() => rating = i),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          icon: Icon(
                            i <= rating
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            color: Colors.amber,
                            size: 28,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Ceritakan pengalamanmu di destinasi ini...',
                      filled: true,
                      fillColor: const Color(0xFFF9F9FF),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (controller.text.trim().isEmpty) return;
                        Navigator.pop(ctx, true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF5B46E8),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Kirim Ulasan',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );

    if (submitted != true) return;

    final review = Review(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      destinationId: widget.destination.id,
      author: 'Kamu',
      rating: rating,
      comment: controller.text.trim(),
      createdAt: DateTime.now(),
      isLocal: true,
    );

    setState(() => _reviews = [review, ..._reviews]);
    widget.onAddReview?.call(review);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Ulasanmu berhasil disimpan.'),
        backgroundColor: const Color(0xFF5B46E8),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Ulasan Wisatawan',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF111C2D),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: const Color(0xFFEEF2FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                _hasRemoteReviews ? 'API' : 'Lokal',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF4225D0),
                ),
              ),
            ),
            const SizedBox(width: 4),
            TextButton.icon(
              onPressed: _openWriteReview,
              icon: const Icon(Icons.rate_review_outlined, size: 16),
              label: const Text('Tulis', style: TextStyle(fontSize: 12)),
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF5B46E8),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(
              _averageRating.toStringAsFixed(1),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: Color(0xFF111C2D),
              ),
            ),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    for (var i = 1; i <= 5; i++)
                      Icon(
                        i <= _averageRating.round()
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 15,
                        color: Colors.amber,
                      ),
                  ],
                ),
                Text(
                  '${_reviews.length} ulasan ditampilkan',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF787587),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (widget.isLoading && _reviews.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              ),
            ),
          )
        else if (_reviews.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'Belum ada ulasan. Jadilah yang pertama menulis!',
              style: TextStyle(fontSize: 12, color: Color(0xFF787587)),
            ),
          )
        else
          ..._reviews.take(3).map(_reviewTile),
      ],
    );
  }

  Widget _reviewTile(Review review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDEDF5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 15,
                backgroundColor: review.isLocal
                    ? const Color(0xFF5B46E8)
                    : const Color(0xFFEEF2FF),
                child: Text(
                  review.initials,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: review.isLocal
                        ? Colors.white
                        : const Color(0xFF4225D0),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.isLocal
                          ? '${review.author} (kamu)'
                          : review.author,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF111C2D),
                      ),
                    ),
                    Text(
                      formatTanggal(review.createdAt),
                      style: const TextStyle(
                        fontSize: 10,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  for (var i = 1; i <= 5; i++)
                    Icon(
                      i <= review.rating
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      size: 13,
                      color: Colors.amber,
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            review.comment,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF474555),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
