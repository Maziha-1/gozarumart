import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';
import '../utils/api_constants.dart';
import 'package:image_picker/image_picker.dart';

class ProductProvider with ChangeNotifier {
  List<ProductModel> _products = [];
  bool _isLoading = false;

  List<ProductModel> get products => [..._products];
  bool get isLoading => _isLoading;

  Future<void> fetchProducts() async {
    _isLoading = true;
    notifyListeners();
    
    final url = Uri.parse('${ApiConstants.baseUrl}/products');
    try {
      final response = await http.get(url);
      final responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData['status'] == 'success') {
        final List<dynamic> productsData = responseData['data'];
        _products = productsData.map((json) => ProductModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load products');
      }
    } catch (e) {
      // Handle error gracefully
      print(e);
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addProduct(ProductModel product, String token, {XFile? imageFile}) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/products');
    
    var request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';
    request.fields['name'] = product.name;
    request.fields['description'] = product.description;
    request.fields['price'] = product.price.toString();
    request.fields['stock'] = product.stock.toString();
    
    if (product.imageUrl != null && product.imageUrl!.isNotEmpty) {
      request.fields['image_url'] = product.imageUrl!;
    }
    
    if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
    }
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    
    if (response.statusCode == 201) {
      await fetchProducts();
    } else {
      throw Exception('Gagal menambah produk: ${response.body}');
    }
  }

  Future<void> updateProduct(int id, Map<String, dynamic> updatedData, String token, {XFile? imageFile}) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/products/$id');
    
    var request = http.MultipartRequest('POST', url);
    request.headers['Authorization'] = 'Bearer $token';
    request.fields['_method'] = 'PUT'; // Laravel requires _method=PUT for multipart form-data
    
    updatedData.forEach((key, value) {
      if (value != null) {
        request.fields[key] = value.toString();
      }
    });
    
    if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
    }
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    
    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      if (responseData['status'] == 'success') {
        final updatedProduct = ProductModel.fromJson(responseData['data']);
        final index = _products.indexWhere((p) => p.id == id);
        if (index >= 0) {
          _products[index] = updatedProduct;
          notifyListeners();
        }
      }
    } else {
      throw Exception('Gagal merubah produk: ${response.body}');
    }
  }

  Future<void> updateStock(int id, int stock, String token) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/products/$id/stock');
    final response = await http.put(url, headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    }, body: json.encode({
      'stock': stock,
    }));
    if (response.statusCode == 200) {
      await fetchProducts();
    } else {
      throw Exception('Gagal update stock');
    }
  }

  Future<void> deleteProduct(int id, String token) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/products/$id');
    final response = await http.delete(url, headers: {
      'Authorization': 'Bearer $token',
    });
    if (response.statusCode == 200) {
      await fetchProducts();
    } else {
      throw Exception('Gagal menghapus produk');
    }
  }
}
