import 'package:flutter/material.dart';
import '../constants/colors.dart';

class CustomTextField extends StatefulWidget {
  final String label;
  final String hintText;
  final TextEditingController controller;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final Widget? suffixIcon;
  final bool isPasswordField;
  final bool isRequired; // New parameter for required field
  final int? minLength; // New parameter for minimum length
  final String? Function(String?)? validator; // Custom validator function

  const CustomTextField({
    Key? key,
    required this.label,
    required this.hintText,
    required this.controller,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.errorText,
    this.onChanged,
    this.suffixIcon,
    this.isPasswordField = false,
    this.isRequired = false, // Default to not required
    this.minLength, // Optional minimum length
    this.validator, // Custom validator
  }) : super(key: key);

  @override
  _CustomTextFieldState createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _isObscured = true;
  String? _validationError;

  void _togglePasswordVisibility() {
    setState(() {
      _isObscured = !_isObscured;
    });
  }

  String? _validateInput(String? value) {
    // Clear previous validation error
    setState(() {
      _validationError = null;
    });

    // Custom validator takes priority
    if (widget.validator != null) {
      return widget.validator!(value);
    }

    // Required field validation
    if (widget.isRequired && (value == null || value.trim().isEmpty)) {
      return 'Please enter ${widget.label.toLowerCase()}';
    }

    // Minimum length validation
    if (widget.minLength != null && value != null && value.isNotEmpty) {
      if (value.length < widget.minLength!) {
        return '${widget.label} must be at least ${widget.minLength} characters';
      }
    }

    // External error from provider
    if (widget.errorText != null && widget.errorText!.isNotEmpty) {
      return widget.errorText;
    }

    return null;
  }

  @override
  void initState() {
    super.initState();
    _isObscured = widget.obscureText;
  }

  @override
  void didUpdateWidget(CustomTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update validation when external error changes
    if (widget.errorText != oldWidget.errorText) {
      _validateInput(widget.controller.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
            fontFamily: 'Inter',
          ),
        ),
        const SizedBox(height: 8),
        TextFormField( // Changed to TextFormField for better validation support
          controller: widget.controller,
          obscureText: widget.isPasswordField ? _isObscured : widget.obscureText,
          keyboardType: widget.keyboardType,
          onChanged: (value) {
            // Validate on change
            final error = _validateInput(value);
            setState(() {
              _validationError = error;
            });
            widget.onChanged?.call(value);
          },
          validator: _validateInput, // For Form validation
          style: TextStyle(
            color: AppColors.textPrimary,
            fontFamily: 'Inter',
          ),
          decoration: InputDecoration(
            hintText: widget.hintText,
            hintStyle: TextStyle(
              color: AppColors.textDisabled,
              fontFamily: 'Inter',
            ),
            filled: true,
            fillColor: AppColors.card,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.error, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.error, width: 2),
            ),
            errorText: _validationError ?? widget.errorText,
            suffixIcon: widget.isPasswordField
                ? IconButton(
              icon: Icon(
                _isObscured ? Icons.visibility_off : Icons.visibility,
                color: AppColors.textSecondary,
              ),
              onPressed: _togglePasswordVisibility,
            )
                : widget.suffixIcon,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}