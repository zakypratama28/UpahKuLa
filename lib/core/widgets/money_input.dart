import 'package:flutter/material.dart';

import '../../app/theme/app_sizes.dart';
import '../../app/theme/app_text.dart';
import '../format/rupiah.dart';

class MoneyInput extends StatelessWidget {
  const MoneyInput({
    super.key,
    required this.controller,
    required this.label,
    required this.onChanged,
    this.autofocus = false,
    this.large = false,
    this.errorText,
    this.hintText = 'Rp0',
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final ValueChanged<int> onChanged;
  final bool autofocus;
  final bool large;
  final String? errorText;
  final String hintText;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: TextInputType.number,
      textInputAction: textInputAction,
      style: large ? AppTextStyles.moneyInput : AppTextStyles.input,
      inputFormatters: const [RupiahInputFormatter()],
      onChanged: (value) => onChanged(parseRupiah(value)),
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixText: 'Rp ',
        errorText: errorText,
        constraints: BoxConstraints(
          minHeight: large ? AppSizes.moneyInput : AppSizes.input,
        ),
      ),
    );
  }
}
