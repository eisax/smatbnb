
import 'package:flutter/material.dart';
import 'package:smatbnb/core/theme.dart';

extension CustomContext on BuildContext {
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;


  ColorScheme get color => Theme.of(this).colorScheme;

  Font get font => Theme.of(this).textTheme.font;
}
