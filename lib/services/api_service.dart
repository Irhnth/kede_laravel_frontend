// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';
import '../models/category.dart';

class ApiService {
  static const String baseUrl = 'http://172.30.199.169:8000/api';

  // ===========================================================================
  // 1. AUTHENTICATION (LOGIN & REGISTER & LOGOUT)
  // ===========================================================================

  /// Fungsi untuk Login
  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {
          'Accept': 'application/json',
        },
        body: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        
        if (jsonResponse['success'] == true) {
          final token = jsonResponse['access_token'];
          final userData = jsonResponse['data'];

          // Simpan Token dan Data User ke Memory HP
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', token);
          await prefs.setString('userName', userData['name']);
          await prefs.setString('userEmail', userData['email']);
          
          return true;
        }
      }
      return false;
    } catch (e) {
      print('Error Login: $e');
      return false;
    }
  }

  /// Fungsi untuk Register
  Future<bool> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {
          'Accept': 'application/json',
        },
        body: {
          'name': name,
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 201) { // 201 Created
        final jsonResponse = json.decode(response.body);
        
        if (jsonResponse['success'] == true) {
          final token = jsonResponse['access_token'];
          final userData = jsonResponse['data'];

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', token);
          await prefs.setString('userName', userData['name']);
          
          return true;
        }
      }
      print('Register Failed: ${response.body}');
      return false;
    } catch (e) {
      print('Error Register: $e');
      return false;
    }
  }

  /// Fungsi untuk Logout
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token != null) {
      try {
        await http.post(
          Uri.parse('$baseUrl/logout'),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        );
      } catch (e) {
        print('Error Logout API: $e');
      }
    }
    await prefs.clear(); 
  }

  // ===========================================================================
  // 2. HELPER (HEADERS WITH TOKEN)
  // ===========================================================================
  
  // Helper untuk mendapatkan Header yang berisi Token Authorization
  Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ===========================================================================
  // 3. PUBLIC DATA (PRODUCTS & CATEGORIES)
  // ===========================================================================

  Future<List<Category>> fetchCategories() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/categories'));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final List data = jsonResponse['data']; 
        return data.map((e) => Category.fromJson(e)).toList();
      } else {
        throw Exception('Failed to load categories: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching categories: $e');
      rethrow;
    }
  }

  Future<List<Product>> fetchProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/products'));

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final List data = jsonResponse['data'];
        return data.map((e) => Product.fromJson(e)).toList();
      } else {
        throw Exception('Failed to load products: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching products: $e');
      rethrow;
    }
  }

  // Fetch Produk berdasarkan Kategori (Fitur Baru)
  Future<List<Product>> fetchProductsByCategory(int categoryId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/products/category/$categoryId'));
      
      if (response.statusCode == 200) {
         final jsonResponse = json.decode(response.body);
         final List data = jsonResponse['data'];
         return data.map((e) => Product.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching products by category: $e');
      return [];
    }
  }

  // ===========================================================================
  // 4. SHOPPING CART FEATURES (Butuh Login)
  // ===========================================================================

  // Ambil data keranjang
  Future<List<dynamic>> fetchCart() async { 
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse('$baseUrl/cart'), headers: headers);
      
      if (response.statusCode == 200) {
         final jsonResponse = json.decode(response.body);
         return jsonResponse['data']; 
      }
      return [];
    } catch (e) {
      print('Error fetch cart: $e');
      return [];
    }
  }

  // Tambah ke keranjang
  Future<bool> addToCart(int productId, int quantity) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/cart'),
        headers: headers,
        body: {'product_id': productId.toString(), 'quantity': quantity.toString()},
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error add to cart: $e');
      return false;
    }
  }

  // Update jumlah item di keranjang
  Future<bool> updateCartQuantity(int cartId, int quantity) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/cart/update/$cartId'),
        headers: headers,
        body: {'quantity': quantity.toString()},
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error update cart: $e');
      return false;
    }
  }

  // Hapus item dari keranjang
  Future<bool> removeFromCart(int cartId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.delete(Uri.parse('$baseUrl/cart/$cartId'), headers: headers);
      return response.statusCode == 200;
    } catch (e) {
      print('Error remove from cart: $e');
      return false;
    }
  }

  // ===========================================================================
  // 5. WISHLIST FEATURES (Butuh Login)
  // ===========================================================================

  // Ambil data wishlist
  Future<List<dynamic>> fetchWishlist() async {
    try {
      final headers = await _getHeaders();
      final response = await http.get(Uri.parse('$baseUrl/wishlist'), headers: headers);
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        return jsonResponse['data'];
      }
      return [];
    } catch (e) {
      print('Error fetch wishlist: $e');
      return [];
    }
  }

  // Tambah/Hapus dari wishlist (Toggle)
  Future<bool> toggleWishlist(int productId) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/wishlist/toggle'),
        headers: headers,
        body: {'product_id': productId.toString()},
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error toggle wishlist: $e');
      return false;
    }
  }

// ... (Kode Authentication, Product, Cart, Wishlist sebelumnya) ...

  // ===========================================================================
  // 6. PROFILE FEATURES
  // ===========================================================================

  Future<bool> updateProfile(String name, String email) async {
    try {
      final headers = await _getHeaders();
      final response = await http.post(
        Uri.parse('$baseUrl/profile/update'),
        headers: headers,
        body: {
          'name': name,
          'email': email,
        },
      );

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true) {
          // Update data di Memory HP agar UI langsung berubah tanpa perlu login ulang
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('userName', name);
          await prefs.setString('userEmail', email);
          return true;
        }
      }
      return false;
    } catch (e) {
      print('Error update profile: $e');
      return false;
    }
  }
}