import 'dart:convert';
import 'package:http/http.dart' as http;

class BitlyService {
  static const String _bitlyToken = "95db87e1feb3683ee9113ea590dd173c808f5f9b";

  static Future<String?> shortenUrl(String longUrl) async {
    if (_bitlyToken.isEmpty) return null;

    try {
      final url = Uri.parse('https://api-ssl.bitly.com/v4/shorten');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_bitlyToken',
        },
        body: jsonEncode({'long_url': longUrl}),
      );

      final body = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return body['link'];
      } else {
        print('Bitly error: ${response.statusCode} -> $body');
      }
    } catch (e) {
      print('Error shortening URL: $e');
    }

    return null;
  }
}
