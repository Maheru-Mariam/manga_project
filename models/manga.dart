class Manga {
  final String id; // Add UUID
  final String title;
  final String author;
  final String imagePath;
  final double price;
  final double rating;
  final String description;
  final String category;
  int quantity;

  Manga({
    required this.id,
    required this.title,
    required this.author,
    required this.imagePath,
    required this.price,
    required this.rating,
    required this.description,
    required this.category,
    this.quantity = 1,
  });

  // From JSON (Supabase)
  factory Manga.fromJson(Map<String, dynamic> json) {
    return Manga(
      id: json['id'],
      title: json['title'],
      author: json['author'],
      imagePath: json['image_path'],
      price: (json['price'] as num).toDouble(),
      rating: (json['rating'] as num).toDouble(),
      description: json['description'],
      category: json['category'],
      quantity: json['quantity'] ?? 1,
    );
  }

  // To JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'image_path': imagePath,
      'price': price,
      'rating': rating,
      'description': description,
      'category': category,
      'quantity': quantity,
    };
  }

  // For comparison
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Manga && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
