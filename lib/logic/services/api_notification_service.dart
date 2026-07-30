import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:glucare_app/core/constants/api_config.dart';

class ApiNotificationService {
  Future<List<dynamic>> fetchNotifications(String userId) async {
    try {
      final url = Uri.parse('${ApiConfig.baseUrl}/notifications/$userId');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data as List<dynamic>;
      } else {
        return [];
      }
    } catch (e) {
      print('Error fetching notifications: $e');
      return [];
    }
  }
}
