import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

abstract class SigninMyApi {
  var client = http.Client();
  static var baseUrl = "https://ifayacapi.theworkpc.com/api";

  static Future<bool> postadUser({
    required String usercode,
    required String password,
    required String firstname,
    required String lastname,
    required String contactno,
    required String empno,
    required String emailId,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/users/new'),
            headers: <String, String>{
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: jsonEncode(<String, String>{
              "usercode": usercode,
              "password": password,
              "firstname": firstname,
              "lastname": lastname,
              "contactno": contactno,
              "empno": empno,
              "email_id": emailId,
            }),
          )
          .timeout(const Duration(seconds: 8));

      log(response.statusCode.toString(), name: "status code");

      if (response.statusCode == 200) {
        debugPrint('User registered successfully');
        return true;
      } else {
        debugPrint('Registration failed with status: ${response.statusCode}');
        return false;
      }
    } on SocketException catch (_) {
      debugPrint('Network error: Internet is disabled');
      return false;
    } on TimeoutException catch (_) {
      debugPrint('Timeout: Server not responding');
      return false;
    } catch (e) {
      log(e.toString(), name: "error");
      return false;
    }
  }

  static Future<bool> updateAdUser({
    required String usercode,
    required String password,
    required String firstname,
    required String lastname,
    required String contactno,
    required String empno,
    required String emailId,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/user/updateUser'),
            headers: <String, String>{
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: jsonEncode(<String, String>{
              "usercode": usercode,
              "password": password,
              "firstname": firstname,
              "lastname": lastname,
              "contactno": contactno,
              "empno": empno,
              "email_id": emailId,
            }),
          )
          .timeout(const Duration(seconds: 8));

      log(response.statusCode.toString(), name: "status code");

      if (response.statusCode == 200) {
        debugPrint('User updated successfully');
        return true;
      } else {
        debugPrint('Update failed with status: ${response.statusCode}');
        return false;
      }
    } on SocketException catch (_) {
      debugPrint('Network error: Internet is disabled');
      return false;
    } on TimeoutException catch (_) {
      debugPrint('Timeout: Server not responding');
      return false;
    } catch (e) {
      log(e.toString(), name: "error");
      return false;
    }
  }

  static Future<Map<String, dynamic>?> fetchUser(String username) async {
    try {
      final response = await http
          .get(
            Uri.parse('$baseUrl/user/$username'),
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
          )
          .timeout(const Duration(seconds: 8));

      log('Fetch user status: ${response.statusCode}', name: "status code");
      log('Response body: ${response.body}', name: "fetchUser");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        log('Parsed data: $data', name: "fetchUser");

        if (data != null && data is Map<String, dynamic>) {
          log('User data received successfully', name: "fetchUser");
          return data;
        } else {
          log('Invalid response format', name: "fetchUser");
          return null;
        }
      } else {
        log(
          'Fetch failed with status: ${response.statusCode}',
          name: "fetchUser",
        );
        return null;
      }
    } on SocketException catch (_) {
      log('Network error: Internet is disabled', name: "fetchUser");
      return null;
    } on TimeoutException catch (_) {
      log('Timeout: Server not responding', name: "fetchUser");
      return null;
    } catch (e) {
      log('Error fetching user: $e', name: "fetchUser");
      return null;
    }
  }
}
