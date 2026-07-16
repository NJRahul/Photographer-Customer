import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://photographer-backend-hfvm.onrender.com/api';
  static const _timeout = Duration(seconds: 30);

  static Future<http.Response> _post(String url, Map<String, dynamic> body) {
    return http
        .post(Uri.parse(url), headers: {'Content-Type': 'application/json'}, body: jsonEncode(body))
        .timeout(_timeout, onTimeout: () => throw 'Request timed out. The server may be starting up — please try again.');
  }

  static Future<http.Response> _get(String url) {
    return http
        .get(Uri.parse(url))
        .timeout(_timeout, onTimeout: () => throw 'Request timed out. The server may be starting up — please try again.');
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _post('$baseUrl/auth/login',
        {'email': email, 'password': password, 'role': 'customer'});
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Login failed';
    return data;
  }

  static Future<Map<String, dynamic>> signup(
      String name, String email, String password, String phone) async {
    final res = await _post('$baseUrl/auth/signup',
        {'name': name, 'email': email, 'password': password, 'phone': phone});
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Signup failed';
    return data;
  }

  static Future<Map<String, dynamic>> createBooking(Map<String, dynamic> booking) async {
    final res = await _post('$baseUrl/bookings', booking);
    if (res.statusCode != 200) throw 'Failed to create booking';
    return jsonDecode(res.body);
  }

  static Future<List<Map<String, dynamic>>> fetchBookings(String customerId) async {
    final res = await _get('$baseUrl/bookings/customer/$customerId');
    if (res.statusCode != 200) throw 'Failed to load bookings';
    return List<Map<String, dynamic>>.from(jsonDecode(res.body));
  }

  static Future<void> cancelBooking(String bookingId) async {
    await http
        .patch(Uri.parse('$baseUrl/bookings/$bookingId/cancel'),
            headers: {'Content-Type': 'application/json'}, body: '{}')
        .timeout(_timeout);
  }

  static Future<void> makePayment(String bookingId) async {
    final res = await http
        .patch(Uri.parse('$baseUrl/bookings/$bookingId/pay'),
            headers: {'Content-Type': 'application/json'}, body: '{}')
        .timeout(_timeout);
    if (res.statusCode != 200) throw 'Payment failed';
  }

  static Future<List<Map<String, dynamic>>> fetchCategories() async {
    final res = await _get('$baseUrl/categories');
    if (res.statusCode != 200) throw 'Failed to load categories';
    return List<Map<String, dynamic>>.from(jsonDecode(res.body));
  }

  static Future<List<Map<String, dynamic>>> fetchServices() async {
    final res = await _get('$baseUrl/services');
    if (res.statusCode != 200) throw 'Failed to load services';
    return List<Map<String, dynamic>>.from(jsonDecode(res.body));
  }

  static Future<List<Map<String, dynamic>>> fetchAddons() async {
    final res = await _get('$baseUrl/addons');
    if (res.statusCode != 200) throw 'Failed to load addons';
    return List<Map<String, dynamic>>.from(jsonDecode(res.body));
  }

  static Future<List<Map<String, dynamic>>> fetchBanners() async {
    final res = await _get('$baseUrl/banners');
    if (res.statusCode != 200) throw 'Failed to load banners';
    return List<Map<String, dynamic>>.from(jsonDecode(res.body));
  }

  static Future<Map<String, dynamic>> validateCoupon(String code, double amount, {String? category}) async {
    final body = <String, dynamic>{'code': code, 'amount': amount};
    if (category != null && category.isNotEmpty) body['category'] = category;
    final res = await _post('$baseUrl/coupons/validate', body);
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Invalid coupon';
    return data;
  }

  static Future<Map<String, dynamic>> fetchPhotographerById(String id) async {
    final res = await _get('$baseUrl/photographers/$id');
    if (res.statusCode != 200) throw 'Failed to load photographer profile';
    return jsonDecode(res.body);
  }

  static Future<Map<String, dynamic>> sendOtp(String email) async {
    final res = await _post('$baseUrl/auth/send-otp', {'email': email});
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Failed to send OTP';
    return data;
  }

  static Future<void> verifyOtp(String email, String otp) async {
    final res = await _post('$baseUrl/auth/verify-otp', {'email': email, 'otp': otp});
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Invalid OTP';
  }

  static Future<void> resetPassword(String email, String password) async {
    final res = await _post('$baseUrl/auth/reset-password', {'email': email, 'password': password});
    final data = jsonDecode(res.body);
    if (res.statusCode != 200) throw data['error'] ?? 'Failed to reset password';
  }

  static Future<List<Map<String, dynamic>>> fetchSubcategories(String categoryId) async {
    final res = await _get('$baseUrl/subcategories?categoryId=$categoryId');
    if (res.statusCode != 200) throw 'Failed to load subcategories';
    return List<Map<String, dynamic>>.from(jsonDecode(res.body));
  }
}
