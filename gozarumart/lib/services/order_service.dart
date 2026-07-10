import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cart_item_model.dart';
import '../utils/api_constants.dart';

class OrderService {
  Future<bool> checkout(List<CartItemModel> items, String token) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/checkout');
    
    final List<Map<String, dynamic>> orderItems = items.map((item) => {
      'product_id': item.product.id,
      'quantity': item.quantity,
    }).toList();

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({'items': orderItems}),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 201 && responseData['status'] == 'success') {
        return true;
      } else {
        throw Exception(responseData['message'] ?? 'Checkout failed');
      }
    } catch (e) {
      print('Checkout Error: $e');
      return false;
    }
  }
}
