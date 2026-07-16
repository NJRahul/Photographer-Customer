import 'storage.dart';

class Session {
  static String? customerId;
  static String? customerName;
  static String? customerEmail;
  static String? customerPhone;
  static String? customerPassword;

  static bool get isLoggedIn => customerId != null && customerId!.isNotEmpty;

  static void set(Map<String, dynamic> user) {
    customerId    = user['id']?.toString();
    customerName  = user['name']?.toString();
    customerEmail = user['email']?.toString();
    customerPhone = user['phone']?.toString();
    AppStorage.write('session_id',    customerId ?? '');
    AppStorage.write('session_name',  customerName ?? '');
    AppStorage.write('session_email', customerEmail ?? '');
    AppStorage.write('session_phone', customerPhone ?? '');
  }

  static void setPassword(String pwd) {
    customerPassword = pwd;
    AppStorage.write('session_pwd', pwd);
  }

  static void restore() {
    final id = AppStorage.read('session_id');
    if (id == null || id.isEmpty) return;
    customerId       = id;
    customerName     = AppStorage.read('session_name');
    customerEmail    = AppStorage.read('session_email');
    customerPhone    = AppStorage.read('session_phone');
    customerPassword = AppStorage.read('session_pwd');
  }

  static void clear() {
    customerId       = null;
    customerName     = null;
    customerEmail    = null;
    customerPhone    = null;
    customerPassword = null;
    AppStorage.delete('session_id');
    AppStorage.delete('session_name');
    AppStorage.delete('session_email');
    AppStorage.delete('session_phone');
    AppStorage.delete('session_pwd');
  }
}
