import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vendor_store_app/global_variables.dart';
import 'package:vendor_store_app/models/vendor.dart';
import 'package:vendor_store_app/provider/vendor_provider.dart';
import 'package:vendor_store_app/services/manage_http_response.dart';
import 'package:vendor_store_app/views/screens/main_vendor_screen.dart';

final providerContainer = ProviderContainer();

class VendorAuthController {
  // Sign up vendors function
  Future<void> signUpVendor({
    required context,
    required String email,
    required String fullName,
    required String password,
  }) async {
    try {
      Vendor vendor = Vendor(
        id: '',
        fullName: fullName,
        email: email,
        state: '',
        city: '',
        locality: '',
        role: '',
        password: password,
      );

      http.Response response = await http.post(
        Uri.parse('$uri/api/vendor/signup'),
        body: vendor.toJson(),
        headers: <String, String>{
          "Content-Type": 'application/json; charset=UTF-8',
        },
      );

      manageHttpResponse(
        response: response,
        context: context,
        onSuccess: () {
          showSnackbar(
            context: context,
            title: 'Vendor account created successfully',
          );
        },
      );
    } catch (e) {
      showSnackbar(context: context, title: 'Error: ${e.toString()}');
    }
  }

  // Sign in vendors function
  Future<void> signInVendor({
    required context,
    required String email,
    required String password,
  }) async {
    try {
      http.Response response = await http.post(
        Uri.parse('$uri/api/vendor/signin'),
        body: jsonEncode({'email': email, 'password': password}),
        headers: <String, String>{
          "Content-Type": 'application/json; charset=UTF-8',
        },
      );

      manageHttpResponse(
        response: response,
        context: context,
        onSuccess: () async {
          SharedPreferences preferences = await SharedPreferences.getInstance();
          //Extract the authentication token from the response body
          String token = jsonDecode(response.body)['token'];
          //Store the authentication token in the shared preferences
          preferences.setString('auth_token', token);
          //Wncode the user vendor data recived from the backend as json
          final vendorJson = jsonEncode(jsonDecode(response.body)['vendor']);
          //Update the user vendor state
          providerContainer.read(vendorProvider.notifier).setVendor(vendorJson);
          //store the data in shared preferences
          await preferences.setString('vendor', vendorJson);

          //Navigate to the main vendor screen
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) {
                return const MainVendorScreen();
              },
            ),
            (route) => false,
          );
          showSnackbar(context: context, title: 'Logged in successfully');
        },
      );
    } catch (e) {
      showSnackbar(context: context, title: 'Error: ${e.toString()}');
    }
  }
}
