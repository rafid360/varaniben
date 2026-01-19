import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://103.71.47.67';

  // Location APIs
  static Future<List<Map<String, dynamic>>> getDivisions() async {
    final response = await http.get(Uri.parse('$baseUrl/api/locations/divisions'));
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    }
    throw Exception('Failed to load divisions');
  }

  static Future<List<Map<String, dynamic>>> getDistricts(String divisionId) async {
    final response = await http.get(Uri.parse('$baseUrl/api/locations/districts/$divisionId'));
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    }
    throw Exception('Failed to load districts');
  }

  static Future<List<Map<String, dynamic>>> getUpazilas(String districtId) async {
    final response = await http.get(Uri.parse('$baseUrl/api/locations/upazilas/$districtId'));
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    }
    throw Exception('Failed to load upazilas');
  }

  // Image Upload
  static Future<String> uploadImage(File imageFile) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/api/upload/single'));

    // Read file bytes and create multipart file with correct filename
    final bytes = await imageFile.readAsBytes();
    final filename = 'image_${DateTime.now().millisecondsSinceEpoch}.jpg';

    request.files.add(http.MultipartFile.fromBytes(
      'image',
      bytes,
      filename: filename,
    ));

    var response = await request.send();
    if (response.statusCode == 200) {
      var responseData = await response.stream.bytesToString();
      var data = json.decode(responseData);
      return data['url'];
    }
    throw Exception('Failed to upload image');
  }

  static Future<List<String>> uploadMultipleImages(List<File> imageFiles) async {
    var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/api/upload/multiple'));

    for (var i = 0; i < imageFiles.length; i++) {
      final bytes = await imageFiles[i].readAsBytes();
      final filename = 'image_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';

      request.files.add(http.MultipartFile.fromBytes(
        'images',
        bytes,
        filename: filename,
      ));
    }

    var response = await request.send();
    if (response.statusCode == 200) {
      var responseData = await response.stream.bytesToString();
      var data = json.decode(responseData);
      return List<String>.from(data['images'].map((img) => img['url']));
    }
    throw Exception('Failed to upload images');
  }

  // Ad APIs
  static Future<Map<String, dynamic>> createAd(Map<String, dynamic> adData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/ads'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(adData),
    );
    if (response.statusCode == 201) {
      return json.decode(response.body);
    }
    throw Exception('Failed to create ad');
  }

  static Future<Map<String, dynamic>> getAds({
    int page = 1,
    int limit = 20,
    String? propertyType,
    String? district,
    int? minPrice,
    int? maxPrice,
    int? bedrooms,
  }) async {
    final queryParams = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (propertyType != null) queryParams['propertyType'] = propertyType;
    if (district != null) queryParams['district'] = district;
    if (minPrice != null) queryParams['minPrice'] = minPrice.toString();
    if (maxPrice != null) queryParams['maxPrice'] = maxPrice.toString();
    if (bedrooms != null) queryParams['bedrooms'] = bedrooms.toString();

    final uri = Uri.parse('$baseUrl/api/ads').replace(queryParameters: queryParams);
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    throw Exception('Failed to load ads');
  }

  static Future<Map<String, dynamic>> getAdById(String id) async {
    final response = await http.get(Uri.parse('$baseUrl/api/ads/$id'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    throw Exception('Failed to load ad');
  }

  static Future<List<Map<String, dynamic>>> searchAds(String query) async {
    final response = await http.get(Uri.parse('$baseUrl/api/ads/search/$query'));
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    }
    throw Exception('Failed to search ads');
  }

  static Future<List<Map<String, dynamic>>> getUserAds(String userId) async {
    final response = await http.get(Uri.parse('$baseUrl/api/ads/user/$userId'));
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    }
    throw Exception('Failed to load user ads');
  }

  static Future<Map<String, dynamic>> updateAd(String id, Map<String, dynamic> adData) async {
    final response = await http.put(
      Uri.parse('$baseUrl/api/ads/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(adData),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    throw Exception('Failed to update ad');
  }

  static Future<void> deleteAd(String id) async {
    final response = await http.delete(Uri.parse('$baseUrl/api/ads/$id'));
    if (response.statusCode != 200) {
      throw Exception('Failed to delete ad');
    }
  }

  static Future<Map<String, dynamic>> toggleAdStatus(String id) async {
    final response = await http.patch(Uri.parse('$baseUrl/api/ads/$id/toggle'));
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    throw Exception('Failed to toggle ad status');
  }

  // Chat APIs
  static Future<Map<String, dynamic>> getOrCreateConversation({
    required String adId,
    required String userId,
    required String ownerId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/chat/conversations'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'adId': adId,
        'userId': userId,
        'ownerId': ownerId,
      }),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    throw Exception('Failed to create conversation');
  }

  static Future<List<Map<String, dynamic>>> getUserConversations(String userId) async {
    final response = await http.get(Uri.parse('$baseUrl/api/chat/conversations/user/$userId'));
    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(json.decode(response.body));
    }
    throw Exception('Failed to load conversations');
  }

  static Future<Map<String, dynamic>> getMessages(String conversationId, {int page = 1}) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/chat/conversations/$conversationId/messages?page=$page'),
    );
    if (response.statusCode == 200) {
      return json.decode(response.body);
    }
    throw Exception('Failed to load messages');
  }

  static Future<Map<String, dynamic>> sendMessage({
    required String conversationId,
    required String senderId,
    required String text,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/chat/messages'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'conversationId': conversationId,
        'senderId': senderId,
        'text': text,
      }),
    );
    if (response.statusCode == 201) {
      return json.decode(response.body);
    }
    throw Exception('Failed to send message');
  }

  static Future<void> markMessagesAsRead(String conversationId, String userId) async {
    await http.put(
      Uri.parse('$baseUrl/api/chat/conversations/$conversationId/read'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'userId': userId}),
    );
  }

  static Future<int> getUnreadCount(String userId) async {
    final response = await http.get(Uri.parse('$baseUrl/api/chat/unread/$userId'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['count'] ?? 0;
    }
    return 0;
  }
}
