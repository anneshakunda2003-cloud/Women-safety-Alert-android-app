import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:auth/models/help_request.dart';
import 'package:auth/utils/constants.dart';
import 'package:auth/utils/utils.dart';
import 'package:auth/services/location_service.dart';

class HelpService {
  static const String baseUri =
      "https://lf51ktmt9e.execute-api.eu-north-1.amazonaws.com/prod";
  final LocationService locationService = LocationService();
  // Create Help Request
  Future<void> postHelpRequest({
    required BuildContext context,
    required String token,
    required String description,
    double? latitude,
    double? longitude,
  }) async {
    try {
      debugPrint('This is a basic log message in help service.dart.');
      // 🔥 Get location before sending API
      final position = await locationService.getCurrentLocation();

      final url = Uri.parse("$baseUri/api/help/createhelp");
      // ✅ Build request body
      final body = jsonEncode({
        'description': description.trim(),
        'latitude': position?.latitude,
        'longitude': position?.longitude,
      });
      final res = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: body,
      );
      final resBody = jsonDecode(res.body);

      if (res.statusCode == 201) {
        //  return 'success';
        showSnackBar(context, 'Help request submitted!');
      } else {
        return resBody['error'] ?? resBody['message'] ?? 'Something went wrong';
        // debugPrint('❌ Error response: ${res.body}');
        // showSnackBar(
        //   context,
        //   resBody['error'] ?? resBody['message'] ?? 'Something went wrong.',
        // );
      }
    } catch (e) {
      debugPrint('❌ Exception in postHelpRequest: $e');
      // return e.toString();
      showSnackBar(context, e.toString());
    }
  }

  // Get all Help Requests
  Future<List<HelpRequest>> getHelpRequests(String token) async {
    final url = Uri.parse("$baseUri/gethelpReq");
    final res = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
      },
    );
    if (res.statusCode == 200) {
      final List body = jsonDecode(res.body);
      return body.map((json) => HelpRequest.fromJson(json)).toList();
    } else {
      debugPrint('Failed to fetch help requests: ${res.body}');
      throw Exception('Failed to fetch help requests');
    }
  }

  // Accept Help Request
  Future<void> acceptHelpRequest({
    required BuildContext context,
    required String token,
    required String requestId,
    required double latitude,
    required double longitude,
  }) async {
    try {
      final res = await http.put(
        Uri.parse('$baseUri/api/help/accept/$requestId'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'latitude': latitude, 'longitude': longitude}),
      );
      if (res.statusCode != 200) {
        throw Exception('Failed to accept request');
      }
      final responseData = jsonDecode(res.body);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(responseData['message'] ?? 'Accepted successfully'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Accept error: $e')));
    }
  }

  Future<void> rejectHelpRequestLocally({
    required BuildContext context,
    required int index,
    required List<HelpRequest> helpRequests,
  }) async {
    try {
      final rejectedDescription = helpRequests[index].description;

      helpRequests.removeAt(index);

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Rejected: $rejectedDescription')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error rejecting request: $e')));
    }
  }

  // Edit Help Request
  Future<void> updateHelpRequest({
    required String token,
    required String requestId,
    required String description,
  }) async {
    final res = await http.put(
      Uri.parse('${Constants.uri}/api/help/$requestId'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'x-auth-token': token,
      },
      body: jsonEncode({'description': description}),
    );

    if (res.statusCode != 200) {
      throw Exception('Failed to update request');
    }
  }

  // Delete Help Request
  Future<void> deleteHelpRequest({
    required String token,
    required String requestId,
  }) async {
    final res = await http.delete(
      Uri.parse('${Constants.uri}/api/help/$requestId'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'x-auth-token': token,
      },
    );

    if (res.statusCode != 200) {
      throw Exception('Failed to delete help request');
    }
  }
}
