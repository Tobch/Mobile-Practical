//Implements DoctorApi using an injectable http.Client
//sending a GET request to [https://jsonplaceholder.typicode.com/users](https://jsonplaceholder.typicode.com/users)

//throwing if the status code is not 200 or the payload is invalid. The client is intentionally left open so 
//Retry on DoctorsScreen can reuse it
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../contract/services.dart';
import '../models/doctor.dart';

class HttpDoctorApi implements DoctorApi {
  HttpDoctorApi({http.Client? client}) : _client = client ?? http.Client();

  static const String _endpoint = 'https://jsonplaceholder.typicode.com/users';

  final http.Client _client;

  @override
  Future<List<Doctor>> fetchDoctors() async {
    final response = await _client.get(Uri.parse(_endpoint));
    if (response.statusCode != 200) {
      throw Exception('Failed to load doctors (HTTP ${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Expected a list of doctors from the API');
    }

    return decoded
        .map((item) => Doctor.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}