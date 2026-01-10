import 'package:flutter/material.dart';
import '../../../../core/utils/validators.dart';

class EmailTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? label;
  
  const EmailTextField({
    super.key,
    required this.controller,
    this.label,
  });
  
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.emailAddress,
      autofillHints: const [AutofillHints.email],
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label ?? 'E-mail',
        hintText: 'vas@email.com',
        prefixIcon: const Icon(Icons.email),
        border: const OutlineInputBorder(),
      ),
      validator: Validators.validateVseEmail,
    );
  }
}

