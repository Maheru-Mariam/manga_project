import 'package:flutter/material.dart';
import 'package:manga_project/models/manga.dart';
import 'package:manga_project/data/app_data.dart';
import 'package:manga_project/supabase_client.dart';
import 'buy_now_page.dart';

class MangaDetailsScreen extends StatefulWidget {
  final Manga manga;
  const MangaDetailsScreen({super.key, required this.manga});

  @override
  State<MangaDetailsScreen> createState() => _MangaDetailsScreenState();
}

class _MangaDetailsScreenState extends State<MangaDetailsScreen> {
  bool isWishlisted = false;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    checkWishlistStatus();
  }

  Future<void> checkWishlistStatus() async {
    final inWishlist = await AppData.isInWishlist(widget.manga);
    setState(() {
      isWishlisted = inWishlist;
      loading = false;
    });
  }

  Future<void> toggleWishlist() async {
    if (isWishlisted) {
      await AppData.removeFromWishlist(widget.manga);
      setState(() => isWishlisted = false);
    } else {
      await AppData.addToWishlist(widget.manga);
      setState(() => isWishlisted = true);
    }
  }

  Future<void> addToCart() async {
    final inCart = await AppData.isInCart(widget.manga);
    if (!inCart) {
      await AppData.addToCart(widget.manga);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Added to cart")));
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Already in cart")));
      }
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
              "\Tk ${widget.manga.price}",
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
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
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
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BuyNowPage(cart: [widget.manga]),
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

                // Wishlist button
                Expanded(
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : OutlinedButton.icon(
                          onPressed: toggleWishlist,
                          icon: Icon(
                            isWishlisted
                                ? Icons.favorite
                                : Icons.favorite_border,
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
                            side: const BorderSide(
                              color: Colors.deepPurpleAccent,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                ),
              ],
            ),

            const SizedBox(height: 32),
            // Reviews Section
            MangaReviewsSection(mangaId: widget.manga.id),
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
  final String mangaId;
  const MangaReviewsSection({super.key, required this.mangaId});

  @override
  State<MangaReviewsSection> createState() => _MangaReviewsSectionState();
}

class _MangaReviewsSectionState extends State<MangaReviewsSection> {
  final TextEditingController _controller = TextEditingController();
  List<Map<String, dynamic>> _reviews = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadReviews();
  }

  Future<void> loadReviews() async {
    try {
      final response = await supabase
          .from('reviews')
          .select('*')
          .eq('manga_id', widget.mangaId)
          .order('created_at', ascending: true);

      print('Reviews loaded: $response'); // Debug print

      setState(() {
        _reviews = (response as List).map((item) {
          return {
            'id': item['id'],
            'comment': item['comment'],
            'user_id': item['user_id'],
            'user_name':
                item['user_name'] ??
                'Anonymous', // Use user_name from reviews table
            'created_at': item['created_at'],
          };
        }).toList();
        loading = false;
      });
    } catch (e) {
      print('Error loading reviews: $e'); // Debug print
      setState(() => loading = false);
    }
  }

  Future<void> _addComment() async {
    if (_controller.text.trim().isEmpty) return;

    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      final userProfile = await supabase
          .from('profiles')
          .select('name')
          .eq('id', userId)
          .single();

      await supabase.from('reviews').insert({
        'manga_id': widget.mangaId,
        'user_id': userId,
        'user_name': userProfile['name'] ?? 'Anonymous',
        'comment': _controller.text.trim(),
      });

      _controller.clear();
      await loadReviews();
    } catch (e) {
      print('Error adding review: $e'); // Debug print
    }
  }

  Future<void> _editComment(Map<String, dynamic> review) async {
    _controller.text = review['comment'];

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
            onPressed: () async {
              try {
                await supabase
                    .from('reviews')
                    .update({
                      'comment': _controller.text.trim(),
                      'updated_at': DateTime.now().toIso8601String(),
                    })
                    .eq('id', review['id']);

                _controller.clear();
                Navigator.pop(context);
                await loadReviews();
              } catch (e) {
                Navigator.pop(context);
              }
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteComment(String reviewId) async {
    try {
      await supabase.from('reviews').delete().eq('id', reviewId);
      await loadReviews();
    } catch (e) {
      print('Error deleting review: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = supabase.auth.currentUser?.id;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Reviews",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        // Comments list
        loading
            ? const Center(child: CircularProgressIndicator())
            : _reviews.isEmpty
            ? const Text(
                "No reviews yet. Be the first!",
                style: TextStyle(color: Colors.grey),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _reviews.length,
                itemBuilder: (context, index) {
                  final review = _reviews[index];
                  final isOwner = review['user_id'] == currentUserId;

                  return Card(
                    color: Colors.grey[850],
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(review['comment']),
                      subtitle: Text(
                        'By ${review['user_name']}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      trailing: isOwner
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.edit,
                                    color: Colors.deepPurpleAccent,
                                  ),
                                  onPressed: () => _editComment(review),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.redAccent,
                                  ),
                                  onPressed: () => _deleteComment(review['id']),
                                ),
                              ],
                            )
                          : null,
                    ),
                  );
                },
              ),

        const SizedBox(height: 16),

        // Input field
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: "Write your review...",
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            suffixIcon: IconButton(
              icon: const Icon(Icons.send, color: Colors.deepPurpleAccent),
              onPressed: _addComment,
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
