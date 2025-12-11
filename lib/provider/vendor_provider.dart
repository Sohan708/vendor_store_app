import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vendor_store_app/models/vendor.dart';

// StateNotifier for managing vendor state
class VendorProvider extends StateNotifier<Vendor?> {
  VendorProvider()
    : super(
        Vendor(
          id: '',
          fullName: '',
          email: '',
          state: '',
          city: '',
          locality: '',
          role: '',
          password: '',
        ),
      );

  //Getter method to extract values from the state
  Vendor get vendor => state!;

  // Method to set vendor user state from json
  //purpose: updte the user state base on json String respresentation from the user
  void setVendor(String vendorJson) {
    state = Vendor.fromJson(vendorJson);
  }

  // Method to clear the vendor state
  void signOut() {
    state = null;
  }
}

// Make the data accessible to the app
final vendorProvider = StateNotifierProvider<VendorProvider, Vendor?>((ref) {
  return VendorProvider();
});
