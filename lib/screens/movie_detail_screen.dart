import 'package:flutter/material.dart';
import '../models/movie.dart';

class MovieDetailScreen extends StatelessWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(movie.title),leading: BackButton()),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (movie.imageUrl.isNotEmpty)
                Center(
                  child: Image.network(
                    movie.imageUrl,
                    height: 250,
                    fit: BoxFit.cover,
                  ),
                ),

              const SizedBox(height: 20),

              Text(
                movie.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              Text("Año: ${movie.year}", style: const TextStyle(fontSize: 18)),
              Text("Director: ${movie.director}", style: const TextStyle(fontSize: 18)),
              Text("Género: ${movie.genre}", style: const TextStyle(fontSize: 18)),

              const SizedBox(height: 20),

              const Text(
                "Sinopsis:",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              Text(
                movie.synopsis,
                style: const TextStyle(fontSize: 16, height: 1.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
