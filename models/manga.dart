class Manga {
  final String title;
  final String author;
  final String imagePath; // use local path
  final double price;
  final double rating;
  final String description;
  final String category;
  int quantity;

  Manga({
    required this.title,
    required this.author,
    required this.imagePath,
    required this.price,
    required this.rating,
    required this.description,
    required this.category,
    this.quantity = 1,
  });
}
