import 'package:flutter/material.dart';

import '../utils/input_formatters.dart';

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.initialValue,
    this.prefixIcon,
    this.suffixIcon,
    this.suffixText,
    this.helperText,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.maxLength,
    this.isPassword = false,
    this.validator,
    this.onChanged,
    this.autofillHints,
  });

  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final String? suffixText;
  final String? helperText;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final int? maxLength;
  final bool isPassword;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final Iterable<String>? autofillHints;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  final _fieldKey = GlobalKey<FormFieldState<String>>();
  final _focusNode = FocusNode();
  late bool _obscured;
  ModalRoute<Object?>? _route;

  bool get _rejectsWhitespace {
    final index = widget.keyboardType?.index;
    return index == TextInputType.emailAddress.index ||
        index == TextInputType.url.index ||
        index == TextInputType.number.index;
  }

  bool get _isPlainText => !widget.isPassword && !_rejectsWhitespace;

  @override
  void initState() {
    super.initState();
    _obscured = widget.isPassword;
    _focusNode.addListener(_validateOnFocusLost);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_validateOnFocusLost);
    _focusNode.dispose();
    super.dispose();
  }

  void _validateOnFocusLost() {
    if (_focusNode.hasFocus || !mounted || widget.validator == null) return;
    if (_route?.isCurrent == false) return;
    final field = _fieldKey.currentState;
    if (field == null || (field.value ?? '').isEmpty) return;
    field.validate();
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: _fieldKey,
      controller: widget.controller,
      initialValue: widget.initialValue,
      focusNode: _focusNode,
      obscureText: _obscured,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      maxLength: widget.maxLength,
      autocorrect: _isPlainText,
      enableSuggestions: !widget.isPassword,
      inputFormatters: [if (_rejectsWhitespace) InputFormatters.noWhitespace],
      validator: widget.validator,
      onChanged: widget.onChanged,
      autofillHints: widget.autofillHints,
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helperText,
        suffixText: widget.suffixText,
        prefixIcon: widget.prefixIcon == null ? null : Icon(widget.prefixIcon),
        suffixIcon:
            widget.suffixIcon ??
            (widget.isPassword ? _buildVisibilityToggle() : null),
      ),
    );
  }

  Widget _buildVisibilityToggle() {
    return IconButton(
      tooltip: _obscured ? 'Показати пароль' : 'Приховати пароль',
      icon: Icon(_obscured ? Icons.visibility : Icons.visibility_off),
      onPressed: () => setState(() => _obscured = !_obscured),
    );
  }
}
