import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lifepresaver/HomeSectionPages/ChemicalDetailPage.dart';
import 'package:lifepresaver/HomeSectionPages/CategoryItems.dart';
import 'dart:async';
import 'cart_service.dart';
import 'CartPage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  Timer? _debounce;

  Stream<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _searchProducts(
      String query) {
    if (query.isEmpty) return Stream.value([]);
    final lowerQuery = query.toLowerCase();

    return FirebaseFirestore.instance
        .collection('products')
        .where('name_lowercase', isGreaterThanOrEqualTo: lowerQuery)
        .where('name_lowercase', isLessThanOrEqualTo: '$lowerQuery\uf8ff')
        .snapshots()
        .map((snapshot) => snapshot.docs);
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value.trim();
    });

    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {});
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = MediaQuery.of(context).size.width > 600;
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: isWeb
          ? AppBar(
        elevation: 1,
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Text(
              "DoctorX",
              style: GoogleFonts.poppins(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(width: 40),
            // Search bar in AppBar for web
            Expanded(
              child: Container(
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  decoration: const InputDecoration(
                    hintText: "Search lab items...",
                    border: InputBorder.none,
                    prefixIcon:
                    Icon(Icons.search, color: Colors.deepPurple),
                    contentPadding:
                    EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart_outlined,
                color: Colors.deepPurple),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CartPage()));
            },
          ),
          const SizedBox(width: 16),
        ],
      )
          : null,
      drawer: isWeb
          ? null
          : Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration:
              const BoxDecoration(color: Colors.deepPurple),
              child: Center(
                child: Text(
                  "DoctorX Menu",
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.home, color: Colors.deepPurple),
              title: const Text("Home"),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading:
              const Icon(Icons.shopping_cart, color: Colors.deepPurple),
              title: const Text("Cart"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CartPage()));
              },
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async =>
          await Future.delayed(const Duration(seconds: 1)),
          child: CustomScrollView(
            slivers: [
              // Mobile-only header
              if (!isWeb)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Text("DoctorX",
                                style: GoogleFonts.poppins(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.deepPurple,
                                )),
                            IconButton(
                              icon: const Icon(
                                  Icons.shopping_cart_outlined,
                                  color: Colors.deepPurple),
                              onPressed: () {
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) => const CartPage()));
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                  color: Colors.black12, blurRadius: 6)
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: _onSearchChanged,
                            decoration: const InputDecoration(
                              hintText: "Search lab items...",
                              prefixIcon: Icon(Icons.search,
                                  color: Colors.deepPurple),
                              border: InputBorder.none,
                              contentPadding:
                              EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Search results
              if (_searchQuery.isNotEmpty)
                SliverToBoxAdapter(
                  child: StreamBuilder<
                      List<QueryDocumentSnapshot<Map<String, dynamic>>>>(
                      stream: _searchProducts(_searchQuery),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        final products = snapshot.data!;
                        if (products.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(20),
                            child: Text("No products found."),
                          );
                        }

                        final crossAxisCount = isWeb ? 4 : 2;

                        return GridView.builder(
                          padding: const EdgeInsets.all(16),
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                          SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: isWeb ? 1.2 : 0.9,
                          ),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final doc = products[index].data();
                            return _exploreItem(
                              context,
                              doc['name'] ?? '',
                              (doc['price'] as num?)?.toDouble() ?? 0.0,
                              doc['imageUrl'] ?? '',
                              products[index].id,
                              doc['description'] ?? '',
                            );
                          },
                        );
                      }),
                ),

              // Categories + Recently searched
              if (_searchQuery.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Categories",
                            style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.deepPurple)),
                        const SizedBox(height: 12),
                        GridView.count(
                          crossAxisCount: isWeb ? 4 : 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          children: [
                            categoryCard(context, "Chemicals",
                                Icons.science, "Chemicals"),
                            categoryCard(context, "Glassware",
                                Icons.wine_bar, "Glassware"),
                            categoryCard(context, "Plasticware",
                                Icons.local_drink, "Plasticware"),
                            categoryCard(
                                context,
                                "Instruments",
                                Icons.medical_services,
                                "Instruments & Misc"),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text("Recently Searched",
                            style: GoogleFonts.poppins(
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: Colors.deepPurple)),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: isWeb ? 250 : 180,
                          child: user == null
                              ? const Center(
                              child: Text(
                                  "Please log in to view recently searched items."))
                              : StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection('normalusers')
                                .doc(user.uid)
                                .collection('recentlySearched')
                                .orderBy('timestamp', descending: true)
                                .snapshots(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData ||
                                  snapshot.data!.docs.isEmpty) {
                                return const Center(
                                    child: Text(
                                        "No recently searched items."));
                              }
                              final recents = snapshot.data!.docs;
                              return ListView.builder(
                                scrollDirection: Axis.horizontal,
                                itemCount: recents.length,
                                itemBuilder: (context, index) {
                                  final productId =
                                  (recents[index].data()
                                  as Map)['productId'];
                                  return FutureBuilder<
                                      DocumentSnapshot<
                                          Map<String, dynamic>>>(
                                    future: FirebaseFirestore.instance
                                        .collection('products')
                                        .doc(productId)
                                        .get(),
                                    builder: (context, snap) {
                                      if (!snap.hasData ||
                                          !snap.data!.exists) {
                                        return const SizedBox.shrink();
                                      }
                                      final doc = snap.data!.data()!;
                                      return Padding(
                                        padding:
                                        const EdgeInsets.only(
                                            right: 12),
                                        child: _exploreItem(
                                          context,
                                          doc['name'] ?? '',
                                          (doc['price'] as num?)
                                              ?.toDouble() ??
                                              0.0,
                                          doc['imageUrl'] ?? '',
                                          productId,
                                          doc['description'] ?? '',
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget categoryCard(
      BuildContext context, String title, IconData icon, String categoryName) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (c) => CategoryItemsPage(categoryName: categoryName)),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 6)
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.deepPurple, size: 30),
            const SizedBox(height: 10),
            Text(title,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.deepPurple,
                )),
          ],
        ),
      ),
    );
  }

  Widget _exploreItem(BuildContext context, String name, double price,
      String imageUrl, String productId, String description) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (c) => ChemicalDetailPage(
                chemicalName: name,
                description: description,
                price: price,
                imageUrl: imageUrl,
                productId: productId,
              )),
        );
      },
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 4)
          ],
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: imageUrl.isNotEmpty
                    ? Image.network(imageUrl,
                    fit: BoxFit.cover, width: double.infinity)
                    : const Icon(Icons.inventory_2_outlined,
                    size: 60, color: Colors.deepPurple),
              ),
            ),
            const SizedBox(height: 6),
            Text(name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.deepPurple)),
            Text("₹${price.toStringAsFixed(2)}",
                style: GoogleFonts.poppins(
                    color: Colors.deepPurple.withOpacity(0.7))),
          ],
        ),
      ),
    );
  }
}
