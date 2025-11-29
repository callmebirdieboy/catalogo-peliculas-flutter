import 'package:flutter/material.dart';
import '../services/movie_service.dart';
import '../models/movie.dart';
import 'edit_movie_screen.dart';
import '../widgets/app_drawer.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _formKey = GlobalKey<FormState>();
  final MovieService _movieService = MovieService();

  // CAMBIA ESTE CORREO POR EL DEL ADMIN
  static const String adminEmail = "admin@gmail.com";

  // Controladores
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _directorController = TextEditingController();
  final TextEditingController _genreController = TextEditingController();
  final TextEditingController _synopsisController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();

  bool _isLoading = false;

  Future<void> _saveMovie() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final movie = Movie(
      id: "",
      title: _titleController.text.trim(),
      year: int.tryParse(_yearController.text.trim()) ?? 0,
      director: _directorController.text.trim(),
      genre: _genreController.text.trim(),
      synopsis: _synopsisController.text.trim(),
      imageUrl: _imageUrlController.text.trim(),
    );

    await _movieService.addMovie(movie);

    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Película agregada correctamente')),
    );

    _titleController.clear();
    _yearController.clear();
    _directorController.clear();
    _genreController.clear();
    _synopsisController.clear();
    _imageUrlController.clear();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final bool isAdmin = (user != null && user.email == adminEmail);

    // 🔒 Protección por rol
    if (!isAdmin) {
      Future.microtask(() {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Solo el administrador puede acceder")),
        );
        Navigator.pop(context);
      });

      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Administrar Películas"),leading: BackButton()),
      drawer: const AppDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Título"),
                validator: (v) => v!.isEmpty ? "Ingresa un título" : null,
              ),
              TextFormField(
                controller: _yearController,
                decoration: const InputDecoration(labelText: "Año"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Ingresa un año" : null,
              ),
              TextFormField(
                controller: _directorController,
                decoration: const InputDecoration(labelText: "Director"),
              ),
              TextFormField(
                controller: _genreController,
                decoration: const InputDecoration(labelText: "Género"),
              ),
              TextFormField(
                controller: _synopsisController,
                decoration: const InputDecoration(labelText: "Sinopsis"),
                maxLines: 4,
              ),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(labelText: "URL de imagen"),
              ),
              const SizedBox(height: 20),

              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _saveMovie,
                      child: const Text("Guardar Película"),
                    ),

              const SizedBox(height: 30),
              const Text(
                "Películas registradas:",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              FutureBuilder<List<Movie>>(
                future: _movieService.getMovies(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Text("No hay películas registradas.");
                  }

                  final movies = snapshot.data!;

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: movies.length,
                    itemBuilder: (context, index) {
                      final movie = movies[index];

                      return Card(
                        child: ListTile(
                          leading: movie.imageUrl.isNotEmpty
                              ? Image.network(
                                  movie.imageUrl,
                                  width: 50,
                                  fit: BoxFit.cover,
                                )
                              : const Icon(Icons.movie),
                          title: Text(movie.title),
                          subtitle: Text(movie.genre),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          EditMovieScreen(movie: movie),
                                    ),
                                  ).then((_) => setState(() {}));
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  await _movieService.deleteMovie(movie.id);
                                  setState(() {});
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}
