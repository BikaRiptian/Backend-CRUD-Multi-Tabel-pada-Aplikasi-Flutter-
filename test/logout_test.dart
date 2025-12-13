import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_applicattion_login_9_5/services/api.dart' as api;

void main() {
  test('ApiService.logout clears token', () async {
    SharedPreferences.setMockInitialValues({'token': 'fake-jwt'});
    final mock = MockClient((request) async {
      if (request.url.path.contains('/auth/logout')) return http.Response(jsonEncode({'message': 'Logged out'}), 200);
      return http.Response('[]', 200);
    });
    api.ApiService.setClient(mock);

    // Ensure token exists
    var token = await api.ApiService.getToken();
    expect(token, isNotNull);

    await api.ApiService.logout();

    token = await api.ApiService.getToken();
    expect(token, isNull);

    api.ApiService.resetClient();
  });
}
