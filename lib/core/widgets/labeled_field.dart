import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_text.dart';
import '../format/rupiah.dart';

class AppFieldLabel extends StatelessWidget {
  const AppFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Text(text, style: AppTextStyles.label),
    );
  }
}

class LabeledTextField extends StatelessWidget {
  const LabeledTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint = '',
    this.keyboardType,
    this.textInputAction,
    this.obscureText = false,
    this.helperText,
    this.errorText,
    this.suffixIcon,
    this.onChanged,
    this.autofocus = false,
    this.inputFormatters,
    this.textAlign = TextAlign.start,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final String? helperText;
  final String? errorText;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final List<TextInputFormatter>? inputFormatters;
  final TextAlign textAlign;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppFieldLabel(label),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          obscureText: obscureText,
          autofocus: autofocus,
          onChanged: onChanged,
          inputFormatters: inputFormatters,
          textAlign: textAlign,
          style: AppTextStyles.input,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            helperText: helperText,
            helperMaxLines: 3,
            errorText: errorText,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}

class LabeledMoneyField extends StatelessWidget {
  const LabeledMoneyField({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.errorText,
    this.hint = '0',
    this.textInputAction = TextInputAction.next,
    this.autofocus = false,
    this.textAlign = TextAlign.start,
    this.helperText,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<int> onChanged;
  final String? errorText;
  final String hint;
  final TextInputAction textInputAction;
  final bool autofocus;
  final TextAlign textAlign;
  final String? helperText;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppFieldLabel(label),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          textInputAction: textInputAction,
          autofocus: autofocus,
          textAlign: textAlign,
          style: AppTextStyles.input,
          inputFormatters: const [RupiahInputFormatter()],
          onChanged: (value) => onChanged(parseRupiah(value)),
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            prefixText: 'Rp ',
            errorText: errorText,
            helperText: helperText,
            helperMaxLines: 2,
          ),
        ),
      ],
    );
  }
}

class LabeledNumberField extends StatelessWidget {
  const LabeledNumberField({
    super.key,
    required this.label,
    required this.controller,
    this.hint = '',
    this.suffixText,
    this.helperText,
    this.errorText,
    this.maxLength,
    this.onChanged,
    this.textInputAction = TextInputAction.next,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final String? suffixText;
  final String? helperText;
  final String? errorText;
  final int? maxLength;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppFieldLabel(label),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.number,
          textInputAction: textInputAction,
          onChanged: onChanged,
          validator: validator,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
          ],
          style: AppTextStyles.input,
          decoration: InputDecoration(
            hintText: hint,
            suffixText: suffixText,
            helperText: helperText,
            helperMaxLines: 2,
            errorText: errorText,
          ),
        ),
      ],
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.label,
    required this.controller,
    this.hint = 'Masukkan kata sandi',
    this.helperText,
    this.errorText,
    this.textInputAction,
    this.onChanged,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final String? helperText;
  final String? errorText;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return LabeledTextField(
      label: widget.label,
      controller: widget.controller,
      hint: widget.hint,
      helperText: widget.helperText,
      errorText: widget.errorText,
      textInputAction: widget.textInputAction,
      obscureText: _obscure,
      onChanged: widget.onChanged,
      validator: widget.validator,
      suffixIcon: IconButton(
        onPressed: () => setState(() => _obscure = !_obscure),
        tooltip: _obscure ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
        icon: Icon(
          _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          color: AppColors.textFaint,
          size: AppSizes.icon,
        ),
      ),
    );
  }
}
