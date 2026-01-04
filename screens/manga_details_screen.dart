import 'package:flutter/material.dart';
import 'package:manga_project/models/manga.dart';
import 'package:manga_project/data/app_data.dart';
import 'buy_now_page.dart';

class MangaDetailsScreen extends StatefulWidget {
  final Manga manga;
  const MangaDetailsScreen({super.key, required this.manga});

  @override
  State<MangaDetailsScreen> createState() => _MangaDetailsScreenState();
}

class _MangaDetailsScreenState extends State<MangaDetailsScreen> {
  bool isWishlisted = false;

  @override
  void initState() {
    super.initState();
    isWishlisted = AppData.isInWishlist(widget.manga);
  }

  void toggleWishlist() {
    setState(() {
      if (isWishlisted) {
        AppData.removeFromWishlist(widget.manga);
        isWishlisted = false;
      } else {
        AppData.addToWishlist(widget.manga);
        isWishlisted = true;
      }
    });
  }

  void addToCart() {
    if (!AppData.isInCart(widget.manga)) {
      AppData.addToCart(widget.manga);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Added to cart")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.manga.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  widget.manga.imagePath,
                  height: 250,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Title & Author
            Text(
              widget.manga.title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(
              "by ${widget.manga.author}",
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),

            // Rating
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber),
                const SizedBox(width: 4),
                Text(
                  widget.manga.rating.toString(),
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Price
            Text(
              "\$${widget.manga.price}",
              style: const TextStyle(
                fontSize: 20,
                color: Colors.deepPurpleAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // Description
            Text(
              widget.manga.description,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),

            // Buttons
            Row(
              children: [
                // Add to Cart button
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: addToCart,
                    icon: const Icon(Icons.shopping_cart),
                    label: const Text("Add to Cart"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple, // Dark purple
                      foregroundColor: Colors.white, // Text and icon color
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(
                        color: Color.fromARGB(255, 206, 175, 255),
                        width: 0.7,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Buy Now button
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigate to BuyNowPage with this manga as a single-item cart
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BuyNowPage(
                            cart: [
                              Manga(
                                title: widget.manga.title,
                                author: widget.manga.author,
                                imagePath: widget.manga.imagePath,
                                price: widget.manga.price,
                                rating: widget.manga.rating,
                                description: widget.manga.description,
                                category: widget.manga.category,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purpleAccent.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(
                        color: Color.fromARGB(255, 188, 147, 255),
                        width: 0.7,
                      ),
                    ),
                    child: const Text("Buy Now"),
                  ),
                ),
                const SizedBox(width: 8),

                // Wishlist button with heart icon
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: toggleWishlist,
                    icon: Icon(
                      isWishlisted ? Icons.favorite : Icons.favorite_border,
                      color: isWishlisted
                          ? Colors.white
                          : Colors.deepPurpleAccent,
                    ),
                    label: Text(
                      "Wishlist",
                      style: TextStyle(
                        color: isWishlisted
                            ? Colors.white
                            : Colors.deepPurpleAccent,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: isWishlisted
                          ? Colors.deepPurple
                          : Colors.transparent,
                      side: BorderSide(color: Colors.deepPurpleAccent),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),
            // Reviews Section
            const MangaReviewsSection(),
          ],
        ),
      ),
    );
  }
}

////////////////////////////////////////////////////////////
/// REVIEWS SECTION (STATEFUL WIDGET)
////////////////////////////////////////////////////////////

class MangaReviewsSection extends StatefulWidget {
  const MangaReviewsSection({super.key});

  @override
  State<MangaReviewsSection> createState() => _MangaReviewsSectionState();
}

class _MangaReviewsSectionState extends State<MangaReviewsSection> {
  final TextEditingController _controller = TextEditingController();
  final List<String> _comments = [];

  void _addComment() {
    if (_controller.text.trim().isEmpty) return;

    setState(() {
      _comments.add(_controller.text.trim());
      _controller.clear();
    });
  }

  void _editComment(int index) {
    _controller.text = _comments[index];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Edit Review"),
        content: TextField(controller: _controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () {
              _controller.clear();
              Navigator.pop(context);
            },
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _comments[index] = _controller.text.trim();
                _controller.clear();
              });
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _deleteComment(int index) {
    setState(() {
      _comments.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Reviews",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        // Comments list first
        _comments.isEmpty
            ? const Text(
                "No reviews yet. Be the first!",
                style: TextStyle(color: Colors.grey),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _comments.length,
                itemBuilder: (context, index) {
                  return Card(
                    color: Colors.grey[850],
                    child: ListTile(
                      title: Text(_comments[index]),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.amber),
                            onPressed: () => _editComment(index),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.redAccent,
                            ),
                            onPressed: () => _deleteComment(index),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

        const SizedBox(height: 16),

        // Input field after the list
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: "Write your review...",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            suffixIcon: IconButton(
              icon: const Icon(Icons.send),
              onPressed: _addComment,
            ),
          ),
        ),
      ],
    );
  }
}
