import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:faker/faker.dart';
import 'data_models.dart';

class ApiService {
  final Faker _faker = Faker();

  Future<List<Post>> fetchPosts({int page = 1, int limit = 10}) async {
    try {
      final response = await http.get(Uri.parse('https://picsum.photos/v2/list?page=$page&limit=$limit'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) {
          final user = User(
            id: _faker.guid.guid(),
            username: _faker.internet.userName(),
            email: _faker.internet.email(),
            avatarUrl: 'https://i.pravatar.cc/150?u=${item['id']}',
            followerIds: [],
            followingIds: [],
          );
          return Post(
            id: 'api_${item['id']}',
            user: user,
            imageUrl: item['download_url'] ?? 'https://picsum.photos/1080/1350',
            description: _faker.lorem.sentence(),
            createdAt: DateTime.now().subtract(Duration(hours: _faker.randomGenerator.integer(100))),
            likeCount: _faker.randomGenerator.integer(1000),
            commentCount: _faker.randomGenerator.integer(200),
          );
        }).toList();
      } else {
        throw Exception('Failed to load posts');
      }
    } catch (e) {
      // ignore: avoid_print
      print(e);
      return [];
    }
  }
}