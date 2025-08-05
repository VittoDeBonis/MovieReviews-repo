import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie.dart';
import '../models/review.dart';

class ApiService {
  static const String baseUrl = 'http://www.omdbapi.com/';
  static const String apiKey = 'bd7e22ea'; // Sostituisci con la tua API key OMDB
  static const String reviewsKey = 'movie_reviews';

  Future<List<Movie>> getPopularMovies({int page = 1}) async {
    try {
      // OMDB non ha un endpoint per film popolari, quindi cerchiamo per alcuni titoli comuni
      // In alternativa, puoi modificare questo metodo per accettare un termine di ricerca
      final searchTerms = ['action', 'comedy', 'drama', 'thriller'];
      final List<Movie> allMovies = [];

      for (String term in searchTerms) {
        final response = await http.get(
          Uri.parse('${baseUrl}?apikey=$apiKey&s=$term&type=movie&page=$page'),
        );

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          if (data['Response'] == 'True' && data['Search'] != null) {
            final List<dynamic> results = data['Search'];
            for (var movieData in results) {
              allMovies.add(Movie.fromJson(movieData));
            }
          }
        }
      }

      // Rimuovi duplicati basandosi sull'ID
      final uniqueMovies = <String, Movie>{};
      for (var movie in allMovies) {
        uniqueMovies[movie.id.toString()] = movie;
      }

      return uniqueMovies.values.take(20).toList();
    } catch (e) {
      throw Exception('Errore di connessione: $e');
    }
  }

  Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    try {
      final response = await http.get(
        Uri.parse('${baseUrl}?apikey=$apiKey&s=$query&type=movie&page=$page'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['Response'] == 'True' && data['Search'] != null) {
          final List<dynamic> results = data['Search'];
          return results.map((json) => Movie.fromJson(json)).toList();
        } else {
          return [];
        }
      } else {
        throw Exception('Errore nel caricamento dei film');
      }
    } catch (e) {
      throw Exception('Errore di connessione: $e');
    }
  }

  Future<Movie> getMovieDetails(int movieId) async {
    try {
      // Per ora usiamo la ricerca per titolo, dovrai implementare un mapping ID -> IMDb ID
      final response = await http.get(
        Uri.parse('${baseUrl}?apikey=$apiKey&i=tt$movieId&plot=full'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['Response'] == 'True') {
          return Movie.fromJson(data);
        } else {
          throw Exception(data['Error'] ?? 'Film non trovato');
        }
      } else {
        throw Exception('Errore nel caricamento dei dettagli del film');
      }
    } catch (e) {
      throw Exception('Errore di connessione: $e');
    }
  }

  Future<Movie> getMovieDetailsByImdbId(String imdbId) async {
    try {
      final response = await http.get(
        Uri.parse('${baseUrl}?apikey=$apiKey&i=$imdbId&plot=full'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['Response'] == 'True') {
          return Movie.fromJson(data);
        } else {
          throw Exception(data['Error'] ?? 'Film non trovato');
        }
      } else {
        throw Exception('Errore nel caricamento dei dettagli del film');
      }
    } catch (e) {
      throw Exception('Errore di connessione: $e');
    }
  }

  Future<Movie> getMovieDetailsByTitle(String title, {String? year}) async {
    try {
      String url = '${baseUrl}?apikey=$apiKey&t=$title&plot=full';
      if (year != null && year.isNotEmpty) {
        url += '&y=$year';
      }

      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['Response'] == 'True') {
          return Movie.fromJson(data);
        } else {
          throw Exception(data['Error'] ?? 'Film non trovato');
        }
      } else {
        throw Exception('Errore nel caricamento dei dettagli del film');
      }
    } catch (e) {
      throw Exception('Errore di connessione: $e');
    }
  }

  Future<List<Review>> getReviews(int movieId) async {
    final prefs = await SharedPreferences.getInstance();
    final reviewsJson = prefs.getStringList(reviewsKey) ?? [];

    return reviewsJson
        .map((json) => Review.fromJson(jsonDecode(json)))
        .where((review) => review.movieId == movieId)
        .toList();
  }

  Future<void> addReview(Review review) async {
    final prefs = await SharedPreferences.getInstance();
    final reviewsJson = prefs.getStringList(reviewsKey) ?? [];

    reviewsJson.add(jsonEncode(review.toJson()));
    await prefs.setStringList(reviewsKey, reviewsJson);
  }
}


