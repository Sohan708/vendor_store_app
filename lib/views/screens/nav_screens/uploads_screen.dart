import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:vendor_store_app/controllers/categotry_controller.dart';
import 'package:vendor_store_app/controllers/product_controller.dart';
import 'package:vendor_store_app/controllers/subcategory_controller.dart';
import 'package:vendor_store_app/models/category.dart';
import 'package:vendor_store_app/models/subcategory.dart';
import 'package:vendor_store_app/provider/vendor_provider.dart';

class UploadsScreen extends ConsumerStatefulWidget {
  const UploadsScreen({super.key});

  @override
  _UploadsScreenState createState() => _UploadsScreenState();
}

class _UploadsScreenState extends ConsumerState<UploadsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ProductController _productController = ProductController();
  late Future<List<Category>> futureCategories;
  Future<List<SubCategory>>? futureSubCategories;
  Category? selectedCategory;
  SubCategory? selectedSubCategory;
  late String productName;
  late int productPrice;
  late int quantity;
  late String description;

  bool isLoading = false;

  // late String name;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    futureCategories = CategoryController().loadCategories();
  }

  //Create an instance of image picker to handle image selection
  final ImagePicker picker = ImagePicker();

  //initialize an empty list to store the selected images
  List<File> images = [];

  //Define a function to choose image from the gallery
  chooseImage() async {
    //Usethe picker to select an image from the gallery
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    //checked if no image was picked
    if (pickedFile == null) {
      print('No image picked');
    } else {
      //if an image was picked, update the state to add the image to the list
      setState(() {
        images.add(File(pickedFile.path));
      });
    }
  }

  getSubCategoryByCategory(value) async {
    //get subcategory by category name
    futureSubCategories = SubCategoryController()
        .getSubCategoriesByCategoryName(value.name);
    //rest the selected subcategory
    selectedSubCategory = null;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
                childAspectRatio: 1,
              ),
              itemBuilder: (context, index) {
                //if the index is 0, display the add button
                return index == 0
                    ? Center(
                        child: IconButton(
                          icon: Icon(Icons.add),
                          onPressed: chooseImage,
                        ),
                      )
                    : SizedBox(
                        width: 50,
                        height: 50,
                        child: Image.file(images[index - 1]),
                      );
              },
              itemCount:
                  images.length +
                  1, //the number of item in the grid(+1 for the add button)
              shrinkWrap:
                  true, //allow the grid to shrink to fit the available space
              scrollDirection: Axis.vertical,
            ),

            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 200,
                    child: TextFormField(
                      onChanged: (value) {
                        productName = value;
                      },
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter a product name';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Enter Product Name',
                        hintText: 'Enter product name',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: 200,
                    child: TextFormField(
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        productPrice = int.parse(value);
                      },
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter a product price';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Enter Product Price',
                        hintText: 'Enter product price',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: 200,
                    child: TextFormField(
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        quantity = int.parse(value);
                      },
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter a product quantity';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Enter Product Quantity',
                        hintText: 'Enter product quantity',
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: 200,
                    child: FutureBuilder<List<Category>>(
                      future: futureCategories,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        } else if (snapshot.hasError) {
                          return Center(
                            child: Text("Error: ${snapshot.error}"),
                          );
                        } else if (snapshot.data!.isEmpty) {
                          return const Center(child: Text("No Categories"));
                        } else {
                          return DropdownButton<Category>(
                            value: selectedCategory,
                            hint: const Text("Select Category"),
                            onChanged: (value) {
                              setState(() {
                                selectedCategory = value;
                                getSubCategoryByCategory(selectedCategory);
                              });
                              print(selectedCategory!.name);
                            },
                            items: snapshot.data!.map((Category category) {
                              return DropdownMenuItem(
                                value: category,
                                child: Text(category.name),
                              );
                            }).toList(),
                          );
                        }
                      },
                    ),
                  ),
                  SizedBox(
                    width: 200,
                    child: FutureBuilder<List<SubCategory>>(
                      future: futureSubCategories,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        } else if (snapshot.hasError) {
                          return Center(
                            child: Text("Error: ${snapshot.error}"),
                          );
                        } else if (!snapshot.hasData ||
                            snapshot.data!.isEmpty) {
                          return const Center(child: Text("No SubCategories"));
                        } else {
                          return DropdownButton<SubCategory>(
                            value: selectedSubCategory,
                            hint: const Text("Select SubCategory"),
                            onChanged: (value) {
                              setState(() {
                                selectedSubCategory = value;
                              });
                              print(selectedSubCategory!.subCategoryName);
                            },
                            items: snapshot.data!.map((
                              SubCategory subCategory,
                            ) {
                              return DropdownMenuItem(
                                value: subCategory,
                                child: Text(subCategory.subCategoryName),
                              );
                            }).toList(),
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: 400,
                    child: TextFormField(
                      maxLines: 3,
                      maxLength: 400,
                      onChanged: (value) {
                        description = value;
                      },
                      validator: (value) {
                        if (value!.isEmpty) {
                          return 'Please enter a product discription';
                        }
                        return null;
                      },
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Enter Product Discription',
                        hintText: 'Enter product discription',
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(15.0),
              child: InkWell(
                onTap: () async {
                  final vendorId = ref.read(vendorProvider)!.id;
                  final fullName = ref.read(vendorProvider)!.fullName;
                  if (_formKey.currentState!.validate()) {
                    setState(() {
                      isLoading = true;
                    });
                    await _productController
                        .uploadProduct(
                          vendorId: vendorId,
                          fullName: fullName,
                          productName: productName,
                          productPrice: productPrice,
                          quantity: quantity,
                          description: description,
                          category: selectedCategory!.name,
                          subCategory: selectedSubCategory!.subCategoryName,
                          pickedImages: images,
                          context: context,
                        )
                        .whenComplete(() {
                          setState(() {
                            isLoading = false;
                          });
                        });
                    selectedCategory = null;
                    selectedSubCategory = null;
                    images.clear();
                  } else {
                    print('Please enter all the fields');
                  }
                },
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade900,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'Upload Product',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.7,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
