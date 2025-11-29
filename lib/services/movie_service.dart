import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/movie.dart';

class MovieService {
  // Referencia a la colección "movies" en Firestore
  final CollectionReference _moviesCollection =
      FirebaseFirestore.instance.collection('movies');

  /// Obtener todas las películas
  Future<List<Movie>> getMovies() async {
    final snapshot = await _moviesCollection.get();

    return snapshot.docs
        .map(
          (doc) => Movie.fromMap(
            doc.id,
            doc.data() as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  /// Agregar una película nueva (ALTA)
  Future<void> addMovie(Movie movie) async {
    await _moviesCollection.add(movie.toMap());
  }

  /// Eliminar una película por id (BAJA)
  Future<void> deleteMovie(String id) async {
    await _moviesCollection.doc(id).delete();
  }

  Future<void> updateMovie(Movie movie) async {
  await _moviesCollection.doc(movie.id).update(movie.toMap());
}


}
