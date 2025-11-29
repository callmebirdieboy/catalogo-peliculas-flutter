import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';

class EditMovieScreen extends StatefulWidget {
  final Movie movie;

  const EditMovieScreen({super.key, required this.movie});

  @override
  State<EditMovieScreen> createState() => _EditMovieScreenState();
}

class _EditMovieScreenState extends State<EditMovieScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  late TextEditingController _titleController;
  late TextEditingController _yearController;
  late TextEditingController _directorController;
  late TextEditingController _genreController;
  late TextEditingController _synopsisController;
  late TextEditingController _imageUrlController;

  final MovieService _movieService = MovieService();

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.movie.title);
    _yearController = TextEditingController(text: widget.movie.year.toString());
    _directorController = TextEditingController(text: widget.movie.director);
    _genreController = TextEditingController(text: widget.movie.genre);
    _synopsisController = TextEditingController(text: widget.movie.synopsis);
    _imageUrlController = TextEditingController(text: widget.movie.imageUrl);
  }

  Future<void> _updateMovie() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final updatedMovie = Movie(
      id: widget.movie.id,
      title: _titleController.text.trim(),
      year: int.tryParse(_yearController.text.trim()) ?? 0,
      director: _directorController.text.trim(),
      genre: _genreController.text.trim(),
      synopsis: _synopsisController.text.trim(),
      imageUrl: _imageUrlController.text.trim(),
    );

    await _movieService.updateMovie(updatedMovie);

    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Película actualizada correctamente")),
    );

    Navigator.pop(context); // Regresa al AdminScreen
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Editar Película")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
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
                      onPressed: _updateMovie,
                      child: const Text("Guardar cambios"),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
