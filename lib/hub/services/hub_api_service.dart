import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models.dart';

class HubApiService {
  static final Uri feedUri =
      Uri.parse('https://jsonplaceholder.typicode.com/posts');

  Future<List<HubCommunityPost>> fetchCommunityFeed() async {
    final response = await http.get(feedUri, headers: const {
      'Accept': 'application/json'
    }).timeout(const Duration(seconds: 7));
    if (response.statusCode != 200) {
      throw Exception('Community feed returned ${response.statusCode}.');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw Exception('Community feed format was not recognized.');
    }
    return decoded
        .take(4)
        .whereType<Map<String, dynamic>>()
        .map(
          (item) => HubCommunityPost(
            id: (item['id'] as num?)?.toInt() ?? 0,
            title: (item['title'] as String?)?.trim() ?? 'Community update',
            body: (item['body'] as String?)?.trim() ?? '',
          ),
        )
        .toList();
  }

  List<HubCommunityPost> fallbackPosts() {
    return const [
      HubCommunityPost(
        id: 0,
        title: 'Volunteers assembled 300 health kits',
        body:
            'Local volunteers prepared medicine kits and follow-up cards for the next rural health camp.',
      ),
      HubCommunityPost(
        id: 1,
        title: 'A brighter classroom is taking shape',
        body:
            'Desks, books, and learning materials are on the way to a new learning space for 80 children.',
      ),
      HubCommunityPost(
        id: 2,
        title: 'Community kitchens served 1,200 meals',
        body:
            'Thanks to steady contributions, neighborhood kitchens kept their doors open through the week.',
      ),
    ];
  }
}
