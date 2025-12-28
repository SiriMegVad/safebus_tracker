import 'package:http/http.dart' as http;

class ApiService {
  // For Android Emulator use 10.0.2.2
  // For iOS Simulator use localhost
  // For real devices, replace with your PC's local IP like: http://10.0.2.2:5000
  static const String baseUrl = "http://192.168.1.93:5000";

  static Future<String> testBackend() async {
    try {
      final url = Uri.parse("$baseUrl/");
      final response = await http.get(url);

      if (response.statusCode == 200) {
        return response.body; // backend response text
      } else {
        return "Error: ${response.statusCode}";
      }
    } catch (e) {
      return "Failed to connect: $e";
    }
  }
}
