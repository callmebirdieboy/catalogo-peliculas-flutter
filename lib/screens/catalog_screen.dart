import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';
import 'movie_detail_screen.dart';
import '../widgets/app_drawer.dart';
import 'admin_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final MovieService _movieService = MovieService();
  late Future<List<Movie>> _moviesFuture;

  static const String adminEmail = "admin@gmail.com";

  @override
  void initState() {
    super.initState();
    _moviesFuture = _movieService.getMovies();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    // Bloqueo si NO hay usuario autenticado
    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            "Debes iniciar sesión para ver el catálogo",
            style: TextStyle(fontSize: 18),
          ),
        ),
      );
    }

    final bool isAdmin = user.email == adminEmail;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Catálogo de Películas"),
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          const SizedBox(height: 10),

          // ⭐ BOTÓN VISIBLE SOLO PARA ADMIN
          if (isAdmin)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton.icon(
                icon: const Icon(Icons.admin_panel_settings),
                label: const Text("Administrar Películas"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AdminScreen()),
                  );
                },
              ),
            ),

          const SizedBox(height: 10),

          Expanded(
            child: FutureBuilder<List<Movie>>(
              future: _moviesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No hay películas aún"));
                }

                final movies = snapshot.data!;

                return ListView.builder(
                  itemCount: movies.length,
                  itemBuilder: (context, index) {
                    final movie = movies[index];

                    return Card(
                      margin: const EdgeInsets.all(10),
                      child: ListTile(
                        leading: movie.imageUrl.isNotEmpty
                            ? Image.network(movie.imageUrl,
                                width: 50, fit: BoxFit.cover)
                            : const Icon(Icons.movie),
                        title: Text(movie.title),
                        subtitle: Text("${movie.year} • ${movie.genre}"),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MovieDetailScreen(movie: movie),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
