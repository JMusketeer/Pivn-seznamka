import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/utils/validators.dart';

class CodeInputField extends StatefulWidget {
  final TextEditingController controller;
  final Function(String)? onCodeComplete;
  
  const CodeInputField({
    super.key,
    required this.controller,
    this.onCodeComplete,
  });
  
  @override
  State<CodeInputField> createState() => _CodeInputFieldState();
}

class _CodeInputFieldState extends State<CodeInputField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onCodeChanged);
  }
  
  void _onCodeChanged() {
    final text = widget.controller.text.trim().replaceAll(RegExp(r'[^0-9]'), '');
    if (text.length == 6) {
      widget.onCodeComplete?.call(text);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      keyboardType: TextInputType.number,
      textAlign: TextAlign.center,
      maxLength: 6,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6), // Zajistí maximálně 6 znaků
      ],
      decoration: InputDecoration(
        labelText: 'Ověřovací kód',
        hintText: '000000',
        counterText: '',
        prefixIcon: const Icon(Icons.lock),
        border: const OutlineInputBorder(),
      ),
      style: const TextStyle(
        fontSize: 24,
        letterSpacing: 8,
        fontWeight: FontWeight.bold,
      ),
      validator: Validators.validateCode,
      autofocus: true,
      // Validace se spustí pouze po první interakci, ne při každé změně
      autovalidateMode: AutovalidateMode.onUserInteraction,
      // Zajistit, že se automaticky odešle po zadání 6 číslic
      onChanged: (value) {
        // Automaticky očistit jakékoliv nečíselné znaky
        if (value.length > 6) {
          widget.controller.value = TextEditingValue(
            text: value.substring(0, 6),
            selection: TextSelection.collapsed(offset: 6),
          );
        }
      },
    );
  }
  
  @override
  void dispose() {
    widget.controller.removeListener(_onCodeChanged);
    super.dispose();
  }
}

