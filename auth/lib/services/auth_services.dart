import 'dart:convert';
import 'package:auth/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:auth/models/user.dart';
import 'package:auth/providers/user_provider.dart';
import 'package:auth/screens/homepage_screen.dart';
import 'package:auth/screens/signup_screen.dart';
//import 'package:auth/utils/constants.dart';
import 'package:auth/utils/utils.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:auth/services/location_service.dart';

class AuthService {
  static const String baseUri =
      "https://be7i84sh3a.execute-api.eu-north-1.amazonaws.com/prod";
  final LocationService locationService = LocationService();
  Future<void> signUpUser({
    required BuildContext context,
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      User user = User(
        id: '',
        name: name,
        password: password,
        email: email,
        token: '',
      );
      final url = Uri.parse("$baseUri/signup");
      final body = jsonEncode(user.toSignupMap());
      debugPrint("🔹 FINAL URL: $url");
      debugPrint("🔹 BODY: $body");
      http.Response res = await http.post(
        url,
        body: body,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
      );
      //ignore: use_build_context_synchronously
      if (!context.mounted) return;
      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          debugPrint("🔹 Signup successful, navigating to LoginScreen");
          showSnackBar(
            context,
            'Account created! Login with the same credentials!',
          );

          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => LoginScreen(showSuccessMessage: true),
            ),
          );
        },
      );
    } catch (e) {
      debugPrint("❌ Exception in signUpUser: $e");
      if (context.mounted) {
        showSnackBar(context, e.toString());
      }
    }
  }

  Future<void> signInUser({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    try {
      debugPrint("🔹 signInUser called");
      final url = Uri.parse("$baseUri/signin");
      final body = jsonEncode({'email': email, 'password': password});
      debugPrint("🔹 FINAL URL: $url");
      debugPrint("🔹 BODY: $body");
      http.Response res = await http.post(
        url,
        body: body,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
      );
      debugPrint("🔹 STATUS: ${res.statusCode}");
      debugPrint("🔹 RESPONSE BODY: ${res.body}");
      // ignore: use_build_context_synchronously
      if (!context.mounted) return;
      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () async {
          debugPrint("🔹 Signin successful, processing user data");
          var userProvider = Provider.of<UserProvider>(context, listen: false);
          SharedPreferences prefs = await SharedPreferences.getInstance();
          final data = jsonDecode(res.body);
          final userData = data['user'];
          final token = data['token'];
          User user = User(
            id: userData['id'],
            name: userData['name'],
            email: userData['email'],
            token: token,
            password: "",
          );
          userProvider.setUser(user);
          await prefs.setString('x-auth-token', token);
          debugPrint("🔹 User saved: ${user.name}");
          debugPrint("🔹 Token saved to SharedPreferences");
          debugPrint("🔹 Token saved to SharedPreferences");
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const HomePageScreen()),
            (route) => false,
          );
        },
      );
    } catch (e) {
      debugPrint("❌ Exception in signInUser: $e");
      if (context.mounted) {
        showSnackBar(context, e.toString());
      }
    }
  }

  Future<void> updateUserLocation(String token, String userId) async {
    try {
      final position = await locationService.getCurrentLocation();

      if (position == null) {
        debugPrint("❌ Could not fetch location");
        return;
      }

      debugPrint(
        "📍 Updating user location: ${position.latitude}, ${position.longitude}",
      );

      final url = Uri.parse("$baseUri/update-location");

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'userId': userId,
          'latitude': position.latitude,
          'longitude': position.longitude,
        }),
      );

      if (response.statusCode == 200) {
        debugPrint("✅ Location updated successfully");
      } else {
        debugPrint("⚠️ Failed to update location: ${response.body}");
      }
    } catch (e) {
      debugPrint("❌ Error while updating location: $e");
    }
  }

  Future<void> getUserData(BuildContext context) async {
    try {
      var userProvider = Provider.of<UserProvider>(context, listen: false);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('x-auth-token');

      if (token == null || token.isEmpty) {
        print("No auth token found. User is not logged in.");
        return;
      }

      final url = Uri.parse('$baseUri/getUserData');

      http.Response res = await http.get(
        url,
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': 'Bearer $token',
        },
      );
      httpErrorHandle(
        response: res,
        context: context,
        onSuccess: () {
          final user = User.fromJson(res.body); // ✅ directly pass res.body
          userProvider.setUser(user);
        },
      );
    } catch (e) {
      print('Error in getUserData: $e');
      showSnackBar(context, e.toString());
    }
  }

  void signOut(BuildContext context) async {
    final navigator = Navigator.of(context);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('x-auth-token', '');
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const SignupScreen()),
      (route) => false,
    );
  }
}
