import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/login_response.dart';
import '../model/common_response.dart';
import '../model/story.dart';

class ApiService {
  static const String _baseUrl = 'https://story-api.dicoding.dev/v1';

  Future<CommonResponse> register(String name, String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    return CommonResponse.fromJson(jsonDecode(response.body));
  }

  Future<LoginResponse> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    return LoginResponse.fromJson(jsonDecode(response.body));
  }

  Future<StoryResponse> getStories(String token) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/stories'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
      return StoryResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load stories');
    }
  }

  Future<StoryResponse> getStoryDetail(String token, String id) async {
     final response = await http.get(
      Uri.parse('$_baseUrl/stories/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode == 200) {
       // The detail API returns a slightly different structure sometimes, but here we can reuse StoryResponse 
       // or create a StoryDetailResponse. Usually it's { "error": false, "message": "...", "story": {...} }
       final data = jsonDecode(response.body);
       return StoryResponse(
         error: data['error'],
         message: data['message'],
         listStory: [Story.fromJson(data['story'])],
       );
    } else {
      throw Exception('Failed to load story detail');
    }
  }

  Future<CommonResponse> addStory(
    String token,
    String description,
    List<int> bytes,
    String fileName, {
    double? lat,
    double? lon,
  }) async {
    var request = http.MultipartRequest('POST', Uri.parse('$_baseUrl/stories'));
    request.headers.addAll({'Authorization': 'Bearer $token'});
    request.fields['description'] = description;
    if (lat != null) request.fields['lat'] = lat.toString();
    if (lon != null) request.fields['lon'] = lon.toString();

    request.files.add(http.MultipartFile.fromBytes(
      'photo',
      bytes,
      filename: fileName,
    ));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    return CommonResponse.fromJson(jsonDecode(response.body));
  }
}
