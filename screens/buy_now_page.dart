import 'package:flutter/material.dart';
import 'package:manga_project/data/app_data.dart';
import 'package:manga_project/models/manga.dart';
import 'package:manga_project/supabase_client.dart';

class BuyNowPage extends StatefulWidget {
  final List<Manga> cart;
  const BuyNowPage({super.key, required this.cart});

  @override
  State<BuyNowPage> createState() => _BuyNowPageState();
}

class _BuyNowPageState extends State<BuyNowPage> {
  final _formKey = GlobalKey<FormState>();
  String name = "";
  String address = "";
  String cardNumber = "";
  String expiry = "";
  String cvv = "";
  bool processing = false;

  double get totalPrice {
    double total = 0;
    for (var manga in widget.cart) {
      total += manga.price * manga.quantity;
    }
    return total;
  }

  Future<void> _completeOrder() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      setState(() => processing = true);

      try {
        final userId = supabase.auth.currentUser!.id;

        // Insert order
        final orderResponse = await supabase
            .from('orders')
            .insert({
              'user_id': userId,
              'total_price': totalPrice,
              'name': name,
              'address': address,
            })
            .select()
            .single();

        final orderId = orderResponse['id'];

        // Insert order items
        final orderItems = widget.cart
            .map(
              (manga) => {
                'order_id': orderId,
                'manga_id': manga.id,
                'quantity': manga.quantity,
                'price': manga.price,
              },
            )
            .toList();

        await supabase.from('order_items').insert(orderItems);

        // Clear cart from database (only if ordered from cart, not "Buy Now")
        if (widget.cart.length > 1) {
          await AppData.clearCart();
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Order placed successfully!")),
          );

          // Go back to home
          Navigator.popUntil(context, (route) => route.isFirst);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Error placing order: $e")));
        }
      } finally {
        setState(() => processing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Buy Now")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // ----------------- Payment Overview -----------------
              const Text(
                "Order Summary",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    ...widget.cart.map(
                      (manga) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                "${manga.title} x${manga.quantity}",
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            Text(
                              "\$${(manga.price * manga.quantity).toStringAsFixed(2)}",
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Total",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          "\$${totalPrice.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ----------------- Shipping Info -----------------
              const Text(
                "Shipping Info",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "Name"),
                validator: (value) => value!.isEmpty ? "Enter your name" : null,
                onSaved: (value) => name = value!,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "Address"),
                validator: (value) =>
                    value!.isEmpty ? "Enter your address" : null,
                onSaved: (value) => address = value!,
              ),

              const SizedBox(height: 20),

              // ----------------- Payment Info -----------------
              const Text(
                "Payment Info",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "Card Number"),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value!.isEmpty ? "Enter card number" : null,
                onSaved: (value) => cardNumber = value!,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "Expiry (MM/YY)"),
                keyboardType: TextInputType.datetime,
                validator: (value) => value!.isEmpty ? "Enter expiry" : null,
                onSaved: (value) => expiry = value!,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: "CVV"),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? "Enter CVV" : null,
                onSaved: (value) => cvv = value!,
              ),

              const SizedBox(height: 20),

              // ----------------- Pay Button -----------------
              ElevatedButton(
                onPressed: processing ? null : _completeOrder,
                child: processing
                    ? const CircularProgressIndicator()
                    : Text("Buy now"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
