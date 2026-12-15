class Review {
  final String id;
  final String destinationId;
  final String author;
  final int rating;
  final String comment;
  final DateTime createdAt;
  final bool isLocal;

  const Review({
    required this.id,
    required this.destinationId,
    required this.author,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.isLocal = false,
  });

  String get initials {
    final parts = author
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts[1].substring(0, 1))
        .toUpperCase();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'destinationId': destinationId,
    'author': author,
    'rating': rating,
    'comment': comment,
    'createdAt': createdAt.toIso8601String(),
    'isLocal': isLocal,
  };

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id']?.toString() ?? '',
      destinationId: json['destinationId']?.toString() ?? '',
      author: json['author']?.toString() ?? 'Wisatawan',
      rating: ((json['rating'] as num?)?.toInt() ?? 5).clamp(1, 5),
      comment: json['comment']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt']?.toString() ?? '') ??
          DateTime.now(),
      isLocal: json['isLocal'] == true,
    );
  }
}
