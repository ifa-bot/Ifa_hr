import 'package:flutter/material.dart';

class AppImages {
  static const logo = 'assets/YateemLogo.png';
}

class AppIcons {
  static const pdf = 'assets/pdf2-svgrepo-com.svg';
  static const addIcon = 'assets/add-circle-svgrepo-com.svg';
}

class AppTextStyles {
  static TextStyle wagesTitle = TextStyle(
    color: Colors.white,
    fontFamily: 'Lato',
    fontSize: 15,
  );
}

class AppInputDecorations {
  static InputDecoration employeeSearch = const InputDecoration(
    hintText: 'Search Employee',
    labelText: 'Enter the Employee name',
    border: OutlineInputBorder(),
  );
}
