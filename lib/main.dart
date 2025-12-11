import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vendor_store_app/provider/vendor_provider.dart';
import 'package:vendor_store_app/views/screens/auth/login_screen.dart';
import 'package:vendor_store_app/views/screens/main_vendor_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> checkTokenAndUser(WidgetRef ref) async {
      //Obtain an instance of the shared preferences
      SharedPreferences preferences = await SharedPreferences.getInstance();
      //Check if the authentication token exists
      String? token = preferences.getString('auth_token');
      //Check if the user vendor data exists
      String? vendorJson = preferences.getString('vendor');
      //If the authentication token exists
      if (token != null && vendorJson != null) {
        //Update the user vendor state
        ref.read(vendorProvider.notifier).setVendor(vendorJson);
        //Navigate to the main vendor screen
      } else {
        ref.read(vendorProvider.notifier).signOut();
      }
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: FutureBuilder(
        future: checkTokenAndUser(ref),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final vendor = ref.watch(vendorProvider);
          return vendor == null
              ? const MainVendorScreen()
              : const LoginScreen();
        },
      ),
    );
  }
}
