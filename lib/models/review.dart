class Review {
  final String id;
  final int movieId;
  final String userName;
  final String content;
  final double rating;
  final DateTime createdAt;

  Review({
    required this.id,
    required this.movieId,
    required this.userName,
    required this.content,
    required this.rating,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'movieId': movieId,
      'userName': userName,
      'content': content,
      'rating': rating,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'],
      movieId: json['movieId'],
      userName: json['userName'],
      content: json['content'],
      rating: json['rating'].toDouble(),
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}