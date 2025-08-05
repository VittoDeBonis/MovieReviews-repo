import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../models/review.dart';
import '../services/api_service.dart';
import '../widgets/review_card.dart';
import '../widgets/rating_stars.dart';
import 'add_review_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  final ApiService _apiService = ApiService();
  List<Review> _reviews = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    try {
      final reviews = await _apiService.getReviews(widget.movie.id);
      setState(() {
        _reviews = reviews;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  double get averageRating {
    if (_reviews.isEmpty) return 0.0;
    return _reviews.map((r) => r.rating).reduce((a, b) => a + b) / _reviews.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.movie.title),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildMovieHeader(),
            _buildReviewsSection(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddReviewScreen(movie: widget.movie),
            ),
          );
          if (result == true) {
            _loadReviews();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildMovieHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: widget.movie.fullPosterUrl.isNotEmpty
                ? CachedNetworkImage(
              imageUrl: widget.movie.fullPosterUrl,
              width: 120,
              height: 180,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 120,
                height: 180,
                color: Colors.grey[300],
                child: const Icon(Icons.movie, size: 40),
              ),
              errorWidget: (context, url, error) => Container(
                width: 120,
                height: 180,
                color: Colors.grey[300],
                child: const Icon(Icons.error, size: 40),
              ),
            )
                : Container(
              width: 120,
              height: 180,
              color: Colors.grey[300],
              child: const Icon(Icons.movie, size: 40),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.movie.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Data di uscita: ${widget.movie.releaseDate}',
                  style: TextStyle(color: Colors.grey[600]),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('TMDB: '),
                    RatingStars(rating: widget.movie.voteAverage / 2),
                    Text(' ${widget.movie.voteAverage.toStringAsFixed(1)}'),
                  ],
                ),
                if (_reviews.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Text('Utenti: '),
                      RatingStars(rating: averageRating),
                      Text(' ${averageRating.toStringAsFixed(1)}'),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewsSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Trama',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            widget.movie.overview.isNotEmpty
                ? widget.movie.overview
                : 'Nessuna trama disponibile',
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Recensioni (${_reviews.length})',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_reviews.isEmpty)
            const Center(
              child: Text(
                'Nessuna recensione ancora.\nSii il primo a recensire questo film!',
                textAlign: TextAlign.center,
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _reviews.length,
              itemBuilder: (context, index) {
                return ReviewCard(review: _reviews[index]);
              },
            ),
        ],
      ),
    );
  }
}