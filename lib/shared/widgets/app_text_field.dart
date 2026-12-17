import 'package:material_ui/material_ui.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.focusNode,
    this.hint,
    this.helperText,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.obscureText = false,
    this.sensitive = false,
    this.enabled = true,
    this.onChanged,
  }) : assert(!obscureText || maxLines == 1);

  final TextEditingController controller;
  final String label;
  final FocusNode? focusNode;
  final String? hint;
  final String? helperText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final FormFieldValidator<String>? validator;
  final AutovalidateMode autovalidateMode;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int maxLines;
  final bool obscureText;
  final bool sensitive;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final allowTextAssistance =
        !sensitive && !obscureText && keyboardType != TextInputType.url;
    return TextFormField(
      controller: controller,
      enabled: enabled,
      focusNode: focusNode,
      maxLines: maxLines,
      obscureText: obscureText,
      autocorrect: allowTextAssistance,
      enableSuggestions: allowTextAssistance,
      enableIMEPersonalizedLearning: !sensitive && !obscureText,
      smartDashesType: allowTextAssistance ? null : SmartDashesType.disabled,
      smartQuotesType: allowTextAssistance ? null : SmartQuotesType.disabled,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      validator: validator,
      autovalidateMode: autovalidateMode,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        helperText: helperText,
        helperMaxLines: 3,
        errorMaxLines: 3,
        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
        suffixIcon: suffixIcon,
      ),
    );
  }
}
