import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

class ApiService {
  const ApiService();
  static const baseUrl = String.fromEnvironment('API_BASE', defaultValue: 'http://localhost:3000');
  Uri uri(String path) => Uri.parse('$baseUrl$path');
  static const headers = {'Content-Type': 'application/json'};

  Future<dynamic> request(Future<http.Response> pending) async {
    final response = await pending.timeout(const Duration(seconds: 8));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('서버 응답 오류 (${response.statusCode})');
    }
    return response.body.isEmpty ? null : jsonDecode(utf8.decode(response.bodyBytes));
  }

  Future<List<SmokingRecord>> fetchRecords() async {
    final data = await request(http.get(uri('/records'))) as List<dynamic>;
    return data.map((e) => SmokingRecord.fromJson(e as Map<String, dynamic>)).toList();
  }
  Future<int> fetchTarget() async {
    final data = await request(http.get(uri('/settings/1'))) as Map<String, dynamic>;
    return readInt(data['target']);
  }
  Future<SmokingRecord> createRecord(Map<String, dynamic> data) async => SmokingRecord.fromJson(
    await request(http.post(uri('/records'), headers: headers, body: jsonEncode(data))) as Map<String, dynamic>);
  Future<SmokingRecord> updateRecord(String id, Map<String, dynamic> data) async => SmokingRecord.fromJson(
    await request(http.patch(uri('/records/${Uri.encodeComponent(id)}'), headers: headers, body: jsonEncode(data))) as Map<String, dynamic>);
  Future<void> deleteRecord(String id) async {
    await request(http.delete(uri('/records/${Uri.encodeComponent(id)}')));
  }
  Future<void> updateTarget(int target) async {
    await request(http.patch(uri('/settings/1'), headers: headers, body: jsonEncode({'target': target})));
  }
}
