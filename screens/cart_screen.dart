import 'package:flutter/material.dart';
import 'package:manga_project/data/app_data.dart';
import 'buy_now_page.dart'; // Import BuyNowPage

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final cart = AppData.cartItems;

    double totalPrice() {
      double total = 0;
      for (var manga in cart) {
        total += manga.price * manga.quantity;
      }
      return total;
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
                        subtitle: Text("\$${manga.price} x ${manga.quantity}"),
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
                                onPressed: () {
                                  setState(() {
                                    if (manga.quantity > 1) {
                                      manga.quantity--;
                                    } else {
                                      AppData.removeFromCart(manga);
                                    }
                                  });
                                },
                              ),
                              Text("${manga.quantity}"),
                              IconButton(
                                icon: const Icon(
                                  Icons.add,
                                  color: Colors.green,
                                ),
                                onPressed: () {
                                  setState(() {
                                    manga.quantity++;
                                  });
                                },
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.redAccent,
                                ),
                                onPressed: () {
                                  setState(() {
                                    AppData.removeFromCart(manga);
                                  });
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
                      "Review Payment (\$${totalPrice().toStringAsFixed(2)})",
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BuyNowPage(cart: cart),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
