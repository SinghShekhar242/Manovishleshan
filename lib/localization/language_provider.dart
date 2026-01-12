import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  String _lang = "";

  String get lang => _lang;

  Future<void> loadLang() async {
    final prefs = await SharedPreferences.getInstance();
    _lang = prefs.getString("lang") ?? "";
    notifyListeners();
  }

  Future<void> setLang(String l) async {
    _lang = l;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString("lang", l);
    notifyListeners();
  }
}
