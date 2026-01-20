import 'package:flutter/material.dart';
import 'package:manga_project/data/app_data.dart';
import 'package:manga_project/models/manga.dart';
import 'buy_now_page.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  List<Manga> cart = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  Future<void> loadCart() async {
    final items = await AppData.getCartItems();
    setState(() {
      cart = items;
      loading = false;
    });
  }

  double totalPrice() {
    double total = 0;
    for (var manga in cart) {
      total += manga.price * manga.quantity;
    }
    return total;
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Cart")),
      body: cart.isEmpty
          ? const Center(
              child: Text("Your cart is empty", style: TextStyle(fontSize: 18)),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    itemCount: cart.length,
                    itemBuilder: (context, index) {
                      final manga = cart[index];
                      return ListTile(
                        leading: Image.asset(manga.imagePath, width: 50),
                        title: Text(manga.title),
                        subtitle: Text(
                          "\Tk ${manga.price} x ${manga.quantity}",
                        ),
                        trailing: SizedBox(
                          width: 140,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.remove,
                                  color: Colors.red,
                                ),
                                onPressed: () async {
                                  if (manga.quantity > 1) {
                                    manga.quantity--;
                                    await AppData.updateCartQuantity(
                                      manga,
                                      manga.quantity,
                                    );
                                  } else {
                                    await AppData.removeFromCart(manga);
                                  }
                                  await loadCart();
                                },
                              ),
                              Text("${manga.quantity}"),
                              IconButton(
                                icon: const Icon(
                                  Icons.add,
                                  color: Colors.green,
                                ),
                                onPressed: () async {
                                  manga.quantity++;
                                  await AppData.updateCartQuantity(
                                    manga,
                                    manga.quantity,
                                  );
                                  await loadCart();
                                },
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () async {
                                  await AppData.removeFromCart(manga);
                                  await loadCart();
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  width: double.infinity,
                  child: ElevatedButton(
                    child: Text(
                      "Review Payment (\Tk ${totalPrice().toStringAsFixed(2)})",
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BuyNowPage(cart: cart),
                        ),
                      ).then((_) => loadCart()); // Reload after payment
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
