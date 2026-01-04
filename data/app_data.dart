import 'package:manga_project/models/manga.dart';

class AppData {
  static List<Manga> cartItems = [];
  static List<Manga> wishlistItems = [];

  // Cart
  static void addToCart(Manga manga) {
    if (!cartItems.contains(manga)) {
      cartItems.add(manga);
    }
  }

  static void removeFromCart(Manga manga) {
    cartItems.remove(manga);
  }

  // Wishlist
  static void addToWishlist(Manga manga) {
    if (!wishlistItems.contains(manga)) {
      wishlistItems.add(manga);
    }
  }

  static void removeFromWishlist(Manga manga) {
    wishlistItems.remove(manga);
  }

  static bool isInWishlist(Manga manga) {
    return wishlistItems.contains(manga);
  }

  static bool isInCart(Manga manga) {
    return cartItems.contains(manga);
  }
}
