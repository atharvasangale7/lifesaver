import 'package:cloud_firestore/cloud_firestore.dart';
import 'BitlyService.dart';

Future<String> getShortLink(String productId, String longUrl) async {
  final docRef = FirebaseFirestore.instance.collection('products').doc(productId);
  final doc = await docRef.get();

  if (doc.exists && doc.data()?['shortLink'] != null) {
    return doc.data()!['shortLink'];
  }

  final shortLink = await BitlyService.shortenUrl(longUrl);
  if (shortLink != null) {
    await docRef.set({'shortLink': shortLink}, SetOptions(merge: true));
    return shortLink;
  }

  return longUrl; // fallback
}
