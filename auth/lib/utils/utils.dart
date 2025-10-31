import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void showSnackBar(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

void httpErrorHandle({
  required http.Response response,
  required BuildContext context,
  required VoidCallback onSuccess,
}) {
  // 🔎 Debug tip (temporary)
  debugPrint("STATUS: ${response.statusCode}");
  debugPrint("BODY: ${response.body}");
  switch (response.statusCode) {
    case 200:
    case 201: // handle signup success
      onSuccess();
      break;
    case 400:
      final data = jsonDecode(response.body);
      //showSnackBar(context, jsonDecode(response.body)['msg']);
      showSnackBar(context, data['msg'] ?? 'Something went wrong');
      break;
    case 500:
      //showSnackBar(context, jsonDecode(response.body)['error']);
      final data = jsonDecode(response.body);
      showSnackBar(context, data['error'] ?? 'Server error');
      break;
    default:
      showSnackBar(context, response.body);
  }
}
