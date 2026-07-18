import 'package:flutter/material.dart';

const Color hackerNewsOrange = Color(0xFFFF6600);
const Color hackerNewsBackground = Color(0xFFF6F6EF);

ThemeData buildAppTheme() {
  return ThemeData(
    primaryColor: hackerNewsOrange,
    colorScheme: ColorScheme.fromSwatch().copyWith(
      primary: hackerNewsOrange,
      secondary: hackerNewsOrange,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: hackerNewsOrange,
      foregroundColor: Colors.white,
    ),
    scaffoldBackgroundColor: hackerNewsBackground,
    fontFamily: 'Verdana',
  );
}