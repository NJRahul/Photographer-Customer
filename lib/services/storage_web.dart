// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

class AppStorage {
  static String? read(String key) {
    final v = html.window.localStorage[key];
    return (v == null || v.isEmpty) ? null : v;
  }

  static void write(String key, String value) {
    html.window.localStorage[key] = value;
  }

  static void delete(String key) {
    html.window.localStorage.remove(key);
  }
}
