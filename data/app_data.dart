import 'package:manga_project/models/manga.dart';
import '../supabase_client.dart';

class AppData {
  // Cart
  static Future<List<Manga>> getCartItems() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return [];

    final response = await supabase
        .from('cart_items')
        .select('*, mangas(*)')
        .eq('user_id', userId);

    return (response as List).map((item) {
      final manga = Manga.fromJson(item['mangas']);
      manga.quantity = item['quantity'];
      return manga;
    }).toList();
  }

  static Future<void> addToCart(Manga manga) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    await supabase.from('cart_items').upsert({
      'user_id': userId,
      'manga_id': manga.id,
      'quantity': manga.quantity,
    });
  }

  static Future<void> updateCartQuantity(Manga manga, int quantity) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    await supabase
        .from('cart_items')
        .update({'quantity': quantity})
        .eq('user_id', userId)
        .eq('manga_id', manga.id);
  }

  static Future<void> removeFromCart(Manga manga) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    await supabase
        .from('cart_items')
        .delete()
        .eq('user_id', userId)
        .eq('manga_id', manga.id);
  }

  static Future<void> clearCart() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    await supabase.from('cart_items').delete().eq('user_id', userId);
  }

  static Future<bool> isInCart(Manga manga) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return false;

    final response = await supabase
        .from('cart_items')
        .select()
        .eq('user_id', userId)
        .eq('manga_id', manga.id)
        .maybeSingle();

    return response != null;
  }

  // Wishlist
  static Future<List<Manga>> getWishlistItems() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return [];

    final response = await supabase
        .from('wishlist_items')
        .select('*, mangas(*)')
        .eq('user_id', userId);

    return (response as List)
        .map((item) => Manga.fromJson(item['mangas']))
        .toList();
  }

  static Future<void> addToWishlist(Manga manga) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    await supabase.from('wishlist_items').insert({
      'user_id': userId,
      'manga_id': manga.id,
    });
  }

  static Future<void> removeFromWishlist(Manga manga) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    await supabase
        .from('wishlist_items')
        .delete()
        .eq('user_id', userId)
        .eq('manga_id', manga.id);
  }

  static Future<bool> isInWishlist(Manga manga) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return false;

    final response = await supabase
        .from('wishlist_items')
        .select()
        .eq('user_id', userId)
        .eq('manga_id', manga.id)
        .maybeSingle();

    return response != null;
  }
}
