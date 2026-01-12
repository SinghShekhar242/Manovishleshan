import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_strings.dart';
import 'language_provider.dart';

String t(BuildContext context, String key) {
  final lang = context.watch<LanguageProvider>().lang;
  return appStrings[lang]?[key] ?? key;
}
