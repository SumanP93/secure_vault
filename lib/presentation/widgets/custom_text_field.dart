import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hintText;
  final String? labelText;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final int maxLines;
  final int? maxLength;
  final bool enabled;
  final bool readOnly;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final void Function()? onTap;
  final void Function(String)? onSubmitted;
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization textCapitalization;
  final bool autocorrect;
  final bool enableSuggestions;
  final EdgeInsetsGeometry? contentPadding;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.labelText,
    required this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.readOnly = false,
    this.validator,
    this.onChanged,
    this.onTap,
    this.onSubmitted,
    this.focusNode,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.contentPadding,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(duration: const Duration(milliseconds: 200), vsync: this);
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.02,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onFocusChange(bool hasFocus) {
    setState(() {
      _isFocused = hasFocus;
    });

    if (hasFocus) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: Focus(
        onFocusChange: _onFocusChange,
        child: TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          obscureText: widget.obscureText,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          maxLines: widget.obscureText ? 1 : widget.maxLines,
          maxLength: widget.maxLength,
          enabled: widget.enabled,
          readOnly: widget.readOnly,
          textCapitalization: widget.textCapitalization,
          autocorrect: widget.autocorrect,
          enableSuggestions: widget.enableSuggestions,
          inputFormatters: widget.inputFormatters,
          style: TextStyle(
            color: widget.enabled ? AppColors.textPrimary : AppColors.textHint,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          cursorColor: AppColors.primary,
          cursorWidth: 2.0,
          cursorHeight: 20,
          decoration: InputDecoration(
            hintText: widget.hintText,
            labelText: widget.labelText,
            hintStyle: TextStyle(color: AppColors.textHint, fontSize: 14, fontWeight: FontWeight.w400),
            labelStyle: TextStyle(
              color: _isFocused ? AppColors.primary : AppColors.textSecondary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
            floatingLabelStyle: const TextStyle(color: AppColors.primary, fontSize: 16, fontWeight: FontWeight.w600),

            // Prefix Icon
            prefixIcon: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                widget.prefixIcon,
                color: _isFocused ? AppColors.primary : (widget.enabled ? AppColors.textSecondary : AppColors.textHint),
                size: 22,
              ),
            ),

            // Suffix Icon
            suffixIcon: widget.suffixIcon,

            // Content Padding
            contentPadding:
                widget.contentPadding ?? EdgeInsets.symmetric(horizontal: 16, vertical: widget.maxLines > 1 ? 16 : 18),

            // Counter Style
            counterStyle: const TextStyle(color: AppColors.textHint, fontSize: 12),

            // Fill Color
            filled: true,
            fillColor: widget.enabled
                ? (_isFocused ? AppColors.surface : AppColors.surface.withOpacity(0.8))
                : AppColors.surfaceLight.withOpacity(0.5),

            // Border Styles
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.surfaceLight, width: 1.5),
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.surfaceLight, width: 1.5),
            ),

            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.primary, width: 2.0),
            ),

            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.error, width: 1.5),
            ),

            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColors.error, width: 2.0),
            ),

            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.textHint.withOpacity(0.3), width: 1.5),
            ),

            // Error Style
            errorStyle: const TextStyle(color: AppColors.error, fontSize: 12, fontWeight: FontWeight.w500),

            // Error Max Lines
            errorMaxLines: 2,
          ),

          // Callbacks
          validator: widget.validator,
          onChanged: widget.onChanged,
          onTap: widget.onTap,
          onFieldSubmitted: widget.onSubmitted,
        ),
      ),
    );
  }
}

// Extension for common validators
extension CustomTextFieldValidators on CustomTextField {
  static String? emailValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Please enter a valid email';
    }

    return null;
  }

  static String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    return null;
  }

  static String? requiredValidator(String? value, {String? fieldName}) {
    if (value == null || value.trim().isEmpty) {
      return '${fieldName ?? 'This field'} is required';
    }
    return null;
  }

  static String? phoneValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional field
    }

    final phoneRegex = RegExp(r'^[0-9]{10}$');

    if (!phoneRegex.hasMatch(value.trim())) {
      return 'Please enter a valid 10-digit phone number';
    }

    return null;
  }

  static String? urlValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Optional field
    }

    final urlRegex = RegExp(r'^(https?:\/\/)?([\da-z\.-]+)\.([a-z\.]{2,6})([\/\w \.-]*)*\/?$');

    if (!urlRegex.hasMatch(value.trim())) {
      return 'Please enter a valid URL';
    }

    return null;
  }

  static String? minLengthValidator(String? value, int minLength) {
    if (value == null || value.isEmpty) {
      return null;
    }

    if (value.length < minLength) {
      return 'Must be at least $minLength characters';
    }

    return null;
  }

  static String? maxLengthValidator(String? value, int maxLength) {
    if (value == null || value.isEmpty) {
      return null;
    }

    if (value.length > maxLength) {
      return 'Must not exceed $maxLength characters';
    }

    return null;
  }
}

// Common input formatters
class CustomInputFormatters {
  // Allows only numbers
  static final numbersOnly = [FilteringTextInputFormatter.digitsOnly];

  // Allows only letters
  static final lettersOnly = [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]'))];

  // Allows letters, numbers, and spaces
  static final alphanumeric = [FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9 ]'))];

  // Email format (no spaces)
  static final email = [FilteringTextInputFormatter.deny(RegExp(r'\s'))];

  // Phone number format (only digits and +)
  static final phone = [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]'))];

  // URL format (no spaces)
  static final url = [FilteringTextInputFormatter.deny(RegExp(r'\s'))];

  // Password (no spaces)
  static final password = [FilteringTextInputFormatter.deny(RegExp(r'\s'))];

  // Custom length limiter
  static List<TextInputFormatter> maxLength(int length) {
    return [LengthLimitingTextInputFormatter(length)];
  }
}
