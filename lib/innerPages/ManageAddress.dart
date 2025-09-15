import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ManageAddressPage extends StatefulWidget {
  const ManageAddressPage({super.key});

  @override
  State<ManageAddressPage> createState() => _ManageAddressPageState();
}

class _ManageAddressPageState extends State<ManageAddressPage> {
  final user = FirebaseAuth.instance.currentUser;
  final TextEditingController _addressController = TextEditingController();

  Future<void> addAddress() async {
    if (_addressController.text.trim().isEmpty || user == null) return;

    String newAddress = _addressController.text.trim();

    // Add address to user's addresses subcollection in 'orders'
    await FirebaseFirestore.instance
        .collection('orders')
        .doc(user!.uid)
        .collection('addresses')
        .add({
      'address': newAddress,
      'timestamp': FieldValue.serverTimestamp(),
    });

    // Update all 'pending' or 'accepted' orders with the new address
    QuerySnapshot orderSnapshot = await FirebaseFirestore.instance
        .collection('orders')
        .where('userId', isEqualTo: user!.uid)
        .where('status', whereIn: ['pending', 'accepted'])
        .get();

    for (var doc in orderSnapshot.docs) {
      await doc.reference.update({'address': newAddress});
    }

    _addressController.clear();
    Navigator.pop(context);
  }

  Future<void> deleteAddress(String docId) async {
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('orders')
        .doc(user!.uid)
        .collection('addresses')
        .doc(docId)
        .delete();
  }

  void showAddAddressDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add New Address"),
        content: TextField(
          controller: _addressController,
          decoration: const InputDecoration(hintText: "Enter address"),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: addAddress,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = MediaQuery.of(context).size.width > 600;

    Widget content = user == null
        ? const Center(child: Text("Please log in to view addresses."))
        : StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .doc(user!.uid)
          .collection('addresses')
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No saved addresses."));
        }

        final addresses = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: addresses.length,
          itemBuilder: (context, index) {
            final addressDoc = addresses[index];
            final address = addressDoc['address'];

            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 3,
              margin: const EdgeInsets.only(bottom: 16),
              color: Colors.white.withOpacity(0.95),
              child: ListTile(
                leading:
                const Icon(Icons.location_on, color: Colors.deepPurple),
                title: Text(
                  address,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.deepPurple[900],
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () => deleteAddress(addressDoc.id),
                ),
              ),
            );
          },
        );
      },
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Address"),
        backgroundColor: Colors.deepPurple,
        elevation: 4,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: showAddAddressDialog,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [
              Color(0xFFFDE8D4),
              Color(0xFFFAD5D5),
              Color(0xFFE4E0F5),
              Color(0xFFDEE6F6),
            ],
          ),
        ),
        child: Center(
          child: isWeb
              ? Card(
            elevation: 6,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            child: Container(
              width: 500,
              padding: const EdgeInsets.all(32),
              child: content,
            ),
          )
              : content,
        ),
      ),
    );
  }
}
