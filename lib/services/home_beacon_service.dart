import 'dart:convert';
import 'package:http/http.dart' as http;

class HomeBeaconService {
  static const projectId = 'ce9a5c27-3691-40d3-9999-12b918d13f10';
  static const supabaseUrl = 'https://suaukmetnxjciwmejofj.supabase.co';
  static const publishableKey = 'sb_publishable_nHxMdQ3LWqSOVOjxZHDWhQ_T8f0uZO-';

  final http.Client _client;
  HomeBeaconService({http.Client? client}) : _client = client ?? http.Client();

  Future<dynamic> _rpc(String functionName, Map<String, dynamic> body) async {
    final response = await _client
        .post(
          Uri.parse('$supabaseUrl/rest/v1/rpc/$functionName'),
          headers: {
            'apikey': publishableKey,
            'Content-Type': 'application/json',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('Home Beacon request failed (${response.statusCode}).');
    }
    if (response.body.isEmpty) return null;
    return jsonDecode(response.body);
  }

  Future<List<Map<String, dynamic>>> fetchFeed() async {
    final result = await _rpc('home_beacon_public_feed', {'p_project_id': projectId});
    if (result is! List) return [];
    return result.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<Map<String, dynamic>> fetchConfig() async {
    final result = await _rpc('home_beacon_public_config', {'p_project_id': projectId});
    if (result is Map) return Map<String, dynamic>.from(result);
    if (result is List && result.isNotEmpty && result.first is Map) {
      return Map<String, dynamic>.from(result.first as Map);
    }
    return {};
  }

  Future<bool> submitFeedback({
    required String category,
    required String message,
    required String senderName,
  }) async {
    final result = await _rpc('home_beacon_submit_feedback', {
      'p_project_id': projectId,
      'p_category': category,
      'p_message': message,
      'p_sender_name': senderName,
      'p_website': '',
    });
    return result == true;
  }

  void dispose() => _client.close();
}
