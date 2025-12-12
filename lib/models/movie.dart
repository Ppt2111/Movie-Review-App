class Movie {
  final int id;
  final String title;
  final String description;
  final String genre;
  final String posterUrl;
  final double rating;
  final DateTime? createdAt;

  Movie({
    required this.id,
    required this.title,
    required this.description,
    required this.genre,
    required this.posterUrl,
    this.rating = 0.0,
    this.createdAt,
  });

  // From JSON (from API)
  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      genre: json['genre'] as String? ?? '',
      posterUrl: json['posterUrl'] as String? ?? '',
      rating: (json['rating'] != null)
          ? double.tryParse(json['rating'].toString()) ?? 0.0
          : 0.0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  // To JSON (for API)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'genre': genre,
      'posterUrl': posterUrl,
      'rating': rating,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  // Copy with method for updates
  Movie copyWith({
    int? id,
    String? title,
    String? description,
    String? genre,
    String? posterUrl,
    double? rating,
    DateTime? createdAt,
  }) {
    return Movie(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      genre: genre ?? this.genre,
      posterUrl: posterUrl ?? this.posterUrl,
      rating: rating ?? this.rating,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
