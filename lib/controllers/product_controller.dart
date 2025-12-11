import 'dart:io';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:http/http.dart' as http;
import 'package:vendor_store_app/global_variables.dart';
import 'package:vendor_store_app/models/product.dart';
import 'package:vendor_store_app/services/manage_http_response.dart';

class ProductController {
  Future<void> uploadProduct({
    required String vendorId,
    required String fullName,
    required String productName,
    required int productPrice,
    required int quantity,
    required String description,
    required String category,
    required String subCategory,
    required List<File>? pickedImages,
    required context,
  }) async {
    if (pickedImages != null) {
      final cloudinary = CloudinaryPublic('dwnh4damu', 'ilvkxzjw');
      List<String> images = [];
      //loop through the images and upload them to cloudinary
      for (var i = 0; i < pickedImages.length; i++) {
        CloudinaryResponse cloudinaryResponse = await cloudinary.uploadFile(
          CloudinaryFile.fromFile(pickedImages[i].path, folder: 'productName'),
        );
        //add the secure url to the images list
        images.add(cloudinaryResponse.secureUrl);
      }
      if (category.isNotEmpty && subCategory.isNotEmpty) {
        final Product product = Product(
          id: '',
          vendorId: vendorId,
          fullName: fullName,
          productName: productName,
          productPrice: productPrice,
          quantity: quantity,
          description: description,
          category: category,
          subCategory: subCategory,
          images: images,
        );
        http.Response response = await http.post(
          Uri.parse('$uri/api/add-product'),
          body: product.toJson(),
          headers: <String, String>{
            'Content-Type': 'application/json; charset=UTF-8',
          },
        );
        manageHttpResponse(
          response: response,
          context: context,
          onSuccess: () {
            showSnackbar(context: context, title: 'Product added successfully');
          },
        );
      } else {
        showSnackbar(
          context: context,
          title: 'Category and subcategory are required',
        );
      }
    } else {
      showSnackbar(context: context, title: 'No images selected');
    }
  }
}
