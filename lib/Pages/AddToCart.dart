import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../innerPages/userDetailedPage.dart';

class AddToCart extends StatelessWidget {
  const AddToCart({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final userId = user?.uid;

    if (userId == null) {
      return const Scaffold(
        body: Center(child: Text("User not logged in")),
      );
    }

    return Scaffold(
      body: Row(
        children: [
          // --- Side Navigation ---
          LayoutBuilder(
            builder: (context, constraints) {
              double sideWidth = constraints.maxWidth > 800 ? 250 : 70;
              return Container(
                width: sideWidth,
                color: Colors.deepPurple.shade700,
                child: Column(
                  children: [
                    const SizedBox(height: 50),
                    if (constraints.maxWidth > 800)
                      const Text(
                        "DoctorX",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    const Divider(color: Colors.white54, height: 40),
                    IconButton(
                      icon: const Icon(Icons.home, color: Colors.white),
                      tooltip: "Home",
                      onPressed: () => Navigator.pushNamed(context, "/"),
                    ),
                    IconButton(
                      icon: const Icon(Icons.shopping_cart, color: Colors.white),
                      tooltip: "Cart",
                      onPressed: () {},
                    ),
                    IconButton(
                      icon: const Icon(Icons.person, color: Colors.white),
                      tooltip: "Profile",
                      onPressed: () => Navigator.pushNamed(context, "/profile"),
                    ),
                  ],
                ),
              );
            },
          ),

          // --- Main Content ---
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFFDE8D4),
                    Color(0xFFFAD5D5),
                    Color(0xFFE4E0F5),
                    Color(0xFFDEE6F6),
                  ],
                ),
              ),
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('carts')
                    .doc(userId)
                    .collection('items')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text(
                        "Your cart is empty",
                        style: TextStyle(fontSize: 18),
                      ),
                    );
                  }

                  final cartItems = snapshot.data!.docs.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return {
                      'id': doc.id,
                      'name': data['name'] ?? '',
                      'imageUrl': data['imageUrl'] ?? '',
                      'quantity': data['quantity'] ?? 1,
                      'price': (data['price'] ?? 0).toDouble(),
                    };
                  }).toList();

                  double totalPrice = 0;
                  for (var item in cartItems) {
                    totalPrice += (item['price'] as double) * (item['quantity'] as int);
                  }

                  return Column(
                    children: [
                      // --- Header ---
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        child: const Text(
                          "Your Shopping Cart",
                          style: TextStyle(
                              fontSize: 22, fontWeight: FontWeight.bold),
                        ),
                      ),

                      // --- Cart Items in Table ---
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            headingRowColor: MaterialStateProperty.all(
                                Colors.deepPurple.shade100),
                            columns: const [
                              DataColumn(label: Text("Product")),
                              DataColumn(label: Text("Quantity")),
                              DataColumn(label: Text("Price")),
                              DataColumn(label: Text("Action")),
                            ],
                            rows: cartItems.map((item) {
                              return DataRow(
                                cells: [
                                  DataCell(Row(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: Image.network(
                                          item['imageUrl'],
                                          width: 50,
                                          height: 50,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                          const Icon(Icons.broken_image,
                                              size: 40),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(item['name']),
                                    ],
                                  )),
                                  DataCell(Text("${item['quantity']}")),
                                  DataCell(Text(
                                      "₹${(item['price'] * item['quantity']).toStringAsFixed(2)}")),
                                  DataCell(
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red),
                                      onPressed: () async {
                                        await FirebaseFirestore.instance
                                            .collection('carts')
                                            .doc(userId)
                                            .collection('items')
                                            .doc(item['id'])
                                            .delete();
                                      },
                                    ),
                                  ),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),

                      // --- Checkout ---
                      Container(
                        padding: const EdgeInsets.all(20),
                        alignment: Alignment.centerRight,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 30, vertical: 14),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => UserDetailsPage(
                                  cartItems: cartItems,
                                  product: {
                                    'summary': 'Cart Checkout',
                                    'totalItems': cartItems.length,
                                    'totalPrice': totalPrice,
                                  },
                                ),
                              ),
                            );
                          },
                          child: Text(
                            "Proceed to Order (₹${totalPrice.toStringAsFixed(2)})",
                            style: const TextStyle(
                                fontSize: 16, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
