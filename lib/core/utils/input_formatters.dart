import 'package:flutter/services.dart';

abstract final class InputFormatters {
  static final noWhitespace = FilteringTextInputFormatter.deny(RegExp(r'\s'));

  static final emailOrName = TextInputFormatter.withFunction(
    (oldValue, newValue) => newValue.text.contains('@')
        ? noWhitespace.formatEditUpdate(oldValue, newValue)
        : newValue,
  );
}
