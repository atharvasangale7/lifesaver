import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:share_plus/share_plus.dart';

import 'BitlyService.dart';
import 'ShortLinkhelper.dart';

class ChemicalDetailPage extends StatefulWidget {
  final String chemicalName;
  final String description;
  final double price;
  final String imageUrl;
  final String productId;
  final DocumentReference? productRef;

  const ChemicalDetailPage({
    Key? key,
    required this.chemicalName,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.productId,
    this.productRef,
  }) : super(key: key);

  @override
  State<ChemicalDetailPage> createState() => _ChemicalDetailPageState();
}

class _ChemicalDetailPageState extends State<ChemicalDetailPage> {
  int quantity = 1;
  double averageRating = 0.0;
  int ratingCount = 0;
  double? userRating;
  DocumentReference? productRef;

  final TextEditingController _commentController = TextEditingController();
  File? _selectedImage;

  List<Map<String, dynamic>> relatedProducts = [];
  List<Map<String, dynamic>> remainingProducts = [];

  @override
  void initState() {
    super.initState();
    fetchRatingData();
    fetchRelatedProducts();
    fetchRemainingProducts();
  }

  // ------------------- RATING -------------------
  Future<void> fetchRatingData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final snapshot = await FirebaseFirestore.instance
          .collection('products')
          .doc(widget.productId)
          .get();

      if (!snapshot.exists) return;

      productRef = snapshot.reference;
      final data = snapshot.data()!;
      final ratingsMap = Map<String, dynamic>.from(data['ratings'] ?? {});

      setState(() {
        averageRating = double.parse(
            (data['averageRating'] ?? 0).toDouble().toStringAsFixed(1));
        ratingCount = (data['ratingCount'] ?? 0);
        userRating = user != null && ratingsMap.containsKey(user.uid)
            ? (ratingsMap[user.uid] as num).toDouble()
            : null;
      });
    } catch (e) {
      debugPrint("Error fetching rating: $e");
    }
  }

  Future<void> saveRating(double rating) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    if (productRef == null) {
      productRef =
          FirebaseFirestore.instance.collection('products').doc(widget.productId);
    }

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final snapshot = await transaction.get(productRef!);
      final data = snapshot.data() as Map<String, dynamic>;
      final ratingsMap = Map<String, dynamic>.from(data["ratings"] ?? {});
      ratingsMap[user.uid] = rating;

      final values = ratingsMap.values.map((r) => (r as num).toDouble()).toList();
      final newAverage = values.reduce((a, b) => a + b) / values.length;
      final newCount = values.length;

      transaction.set(
        productRef!,
        {
          'ratings': ratingsMap,
          'averageRating': newAverage,
          'ratingCount': newCount,
        },
        SetOptions(merge: true),
      );

      setState(() {
        userRating = rating;
        averageRating = double.parse(newAverage.toStringAsFixed(1));
        ratingCount = newCount;
      });
    });
  }

  // ------------------- CART -------------------
  Future<void> _addToCart() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final cartRef = FirebaseFirestore.instance
        .collection('carts')
        .doc(user.uid)
        .collection('items')
        .doc(widget.productId);

    final snapshot = await cartRef.get();
    if (snapshot.exists) {
      final newQty = (snapshot['quantity'] as int) + quantity;
      await cartRef.update({'quantity': newQty});
    } else {
      await cartRef.set({
        'productId': widget.productId,
        'name': widget.chemicalName,
        'price': widget.price,
        'quantity': quantity,
        'imageUrl': widget.imageUrl,
      });
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text("Added to cart!")));
  }

  // ------------------- COMMENTS -------------------
  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _selectedImage = File(picked.path));
  }

  Future<void> _submitComment() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _commentController.text.trim().isEmpty) return;

    String? imageUrl;
    if (_selectedImage != null) {
      final ref = FirebaseStorage.instance
          .ref()
          .child('comment_images/${DateTime.now().millisecondsSinceEpoch}_${user.uid}');
      await ref.putFile(_selectedImage!);
      imageUrl = await ref.getDownloadURL();
    }

    final commentData = {
      'userId': user.uid,
      'comment': _commentController.text.trim(),
      'timestamp': Timestamp.now(),
      'imageUrl': imageUrl,
    };

    await FirebaseFirestore.instance
        .collection('userC&I')
        .doc(widget.productId)
        .set({'comments': FieldValue.arrayUnion([commentData])}, SetOptions(merge: true));

    setState(() {
      _commentController.clear();
      _selectedImage = null;
    });
  }

  Widget _buildCommentSection() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('userC&I')
          .doc(widget.productId)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || !snapshot.data!.exists) return const SizedBox();

        final data = snapshot.data!.data() as Map<String, dynamic>;
        final allComments = List<Map<String, dynamic>>.from(data['comments'] ?? []);
        final commentsWithImages = allComments
            .where((c) => c['imageUrl'] != null && (c['imageUrl'] as String).isNotEmpty)
            .toList();

        commentsWithImages.sort((a, b) {
          final at = a['timestamp'] as Timestamp?;
          final bt = b['timestamp'] as Timestamp?;
          return (bt?.compareTo(at ?? Timestamp(0, 0)) ?? 0);
        });

        final latestComments = commentsWithImages.take(3).toList();

        return SizedBox(
          height: 180,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: latestComments.length,
            itemBuilder: (context, index) {
              final comment = latestComments[index];
              final timestamp = (comment['timestamp'] as Timestamp?)?.toDate();
              final formattedTime = timestamp != null
                  ? "${timestamp.day}/${timestamp.month} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}"
                  : "Just now";

              return Container(
                width: 200,
                margin: const EdgeInsets.symmetric(horizontal: 8),
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            child: Text(
                              comment['comment'] ?? '',
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ),
                        if (comment['imageUrl'] != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                comment['imageUrl'],
                                height: 80,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            "Posted on $formattedTime",
                            style: const TextStyle(fontSize: 9, color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // ------------------- RELATED & REMAINING PRODUCTS -------------------
  Future<void> fetchRelatedProducts() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('products')
        .where('section', isEqualTo: 'chemicals')
        .limit(10)
        .get();

    setState(() {
      relatedProducts = snapshot.docs
          .where((doc) => doc.id != widget.productId)
          .map((doc) => {
        'id': doc.id,
        'name': doc['name'],
        'imageUrl': doc['imageUrl'],
        'price': doc['price'],
      })
          .toList();
    });
  }

  Future<void> fetchRemainingProducts() async {
    final snapshot = await FirebaseFirestore.instance.collection('products').get();
    final excludeIds = relatedProducts.map((e) => e['id']).toList() + [widget.productId];

    setState(() {
      remainingProducts = snapshot.docs
          .where((doc) => !excludeIds.contains(doc.id))
          .map((doc) => {
        'id': doc.id,
        'name': doc['name'],
        'imageUrl': doc['imageUrl'],
        'price': doc['price'],
      })
          .toList();
    });
  }

  Widget _buildRelatedProductsWidget() {
    if (relatedProducts.isEmpty) return const SizedBox();

    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: relatedProducts.length,
        itemBuilder: (context, index) {
          final product = relatedProducts[index];
          return GestureDetector(
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ChemicalDetailPage(
                    chemicalName: product['name'],
                    description: '',
                    price: product['price'],
                    imageUrl: product['imageUrl'],
                    productId: product['id'],
                  ),
                ),
              );
            },
            child: Container(
              width: 160,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        product['imageUrl'],
                        height: 100,
                        width: 160,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(product['name'], maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                    Text("₹${product['price']}", style: const TextStyle(color: Colors.green, fontSize: 13)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRemainingProductsWidget() {
    if (remainingProducts.isEmpty) return const SizedBox();

    return SizedBox(
      height: 400,
      child: GridView.builder(
        scrollDirection: Axis.vertical,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: remainingProducts.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 16,
          childAspectRatio: 0.65,
        ),
        itemBuilder: (context, index) {
          final product = remainingProducts[index];
          return GestureDetector(
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => ChemicalDetailPage(
                    chemicalName: product['name'],
                    description: '',
                    price: product['price'],
                    imageUrl: product['imageUrl'],
                    productId: product['id'],
                  ),
                ),
              );
            },
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(12), topRight: Radius.circular(12)),
                    child: Image.network(
                      product['imageUrl'],
                      height: 120,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(6.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product['name'], maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
                        Text("₹${product['price']}", style: const TextStyle(color: Colors.green, fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ------------------- SHARE -------------------
  Future<void> _shareProduct() async {
    final longUrl = 'https://yourapp.com/lander?id=${widget.productId}';
    final shortLink = await getShortLink(widget.productId, longUrl);
    await Share.share('Check this product: $shortLink');
  }

  // ------------------- BUILD -------------------
  @override
  Widget build(BuildContext context) {
    final totalPrice = widget.price * quantity;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chemicalName, style: GoogleFonts.poppins(fontSize: 18)),
        backgroundColor: Colors.deepPurple,
        actions: [IconButton(onPressed: _shareProduct, icon: const Icon(Icons.share, size: 20))],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ----- Main Section: Image + Details -----
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth > 900) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Card(
                          elevation: 3,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.network(
                              widget.imageUrl,
                              height: 250,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(child: _buildProductDetails(totalPrice)),
                    ],
                  );
                } else {
                  return Column(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.network(
                          widget.imageUrl,
                          height: 200,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildProductDetails(totalPrice),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 32),
            const Text("Customer Comments:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _buildCommentSection(),
            const SizedBox(height: 32),
            const Text("Related Products:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _buildRelatedProductsWidget(),
            const SizedBox(height: 32),
            const Text("Other Products:", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            _buildRemainingProductsWidget(),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
        color: Colors.white,
        child: ElevatedButton.icon(
          onPressed: _addToCart,
          icon: const Icon(Icons.shopping_cart_checkout, size: 20),
          label: const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text("Add to Cart", style: TextStyle(fontSize: 16)),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }

  Widget _buildProductDetails(double totalPrice) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.chemicalName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(widget.description, style: const TextStyle(fontSize: 14)),
        const SizedBox(height: 16),
        Row(
          children: [
            RatingBarIndicator(
              rating: averageRating,
              itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
              itemCount: 5,
              itemSize: 22,
            ),
            const SizedBox(width: 8),
            Text("${averageRating.toStringAsFixed(1)} ($ratingCount)", style: const TextStyle(fontSize: 13)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Text("₹${totalPrice.toStringAsFixed(2)}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(width: 24),
            Row(
              children: [
                IconButton(
                  onPressed: () {
                    if (quantity > 1) setState(() => quantity--);
                  },
                  icon: const Icon(Icons.remove_circle_outline, size: 20),
                ),
                Text(quantity.toString(), style: const TextStyle(fontSize: 14)),
                IconButton(
                  onPressed: () => setState(() => quantity++),
                  icon: const Icon(Icons.add_circle_outline, size: 20),
                ),
              ],
            )
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _commentController,
                decoration: const InputDecoration(
                  labelText: "Write a comment",
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  isDense: true,
                ),
                style: const TextStyle(fontSize: 13),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(icon: const Icon(Icons.image, size: 20), onPressed: _pickImage),
            IconButton(icon: const Icon(Icons.send, size: 20), onPressed: _submitComment),
          ],
        ),
        if (_selectedImage != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Image.file(_selectedImage!, height: 100),
          ),
      ],
    );
  }
}
