import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../application/auth/auth_bloc.dart';
import '../../../../application/auth/auth_event.dart';
import '../../../../application/auth/auth_state.dart';
import '../widgets/code_input_field.dart';

class VerifyCodeScreen extends StatefulWidget {
  final String email;
  
  const VerifyCodeScreen({super.key, required this.email});
  
  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  bool _isLoading = false;
  int _cooldownSeconds = 0;
  
  @override
  void initState() {
    super.initState();
    _startCooldown();
  }
  
  void _startCooldown() {
    setState(() => _cooldownSeconds = 60);
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (mounted) {
        setState(() => _cooldownSeconds--);
        return _cooldownSeconds > 0;
      }
      return false;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLoading) {
          setState(() => _isLoading = true);
        } else if (state is AuthAuthenticated) {
          setState(() => _isLoading = false);
          // AuthWrapper automaticky detekuje AuthAuthenticated stav a zobrazí ProfileScreen
          // Nemusíme volat pop() - AuthWrapper reaguje na změnu stavu
          // Pouze zavřeme VerifyCodeScreen
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
        } else if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
          setState(() => _isLoading = false);
        } else if (state is AuthCodeSent) {
          // Pokud se kód znovu odešle, zůstaneme na této stránce
          setState(() => _isLoading = false);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Ověření kódu'),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.email_outlined,
                  size: 64,
                  color: Colors.amber,
                ),
                const SizedBox(height: 24),
                Text(
                  'Zadejte 6místný kód',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'Odesláno na: ${widget.email}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                CodeInputField(
                  controller: _codeController,
                  onCodeComplete: (code) {
                    if (_formKey.currentState!.validate()) {
                      _handleVerify();
                    }
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleVerify,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Ověřit'),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _cooldownSeconds > 0
                      ? null
                      : () {
                          context.read<AuthBloc>().add(
                            ResendCodeRequested(widget.email),
                          );
                          _startCooldown();
                        },
                  child: Text(
                    _cooldownSeconds > 0
                        ? 'Znovu odeslat za $_cooldownSeconds s'
                        : 'Znovu odeslat kód',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  void _handleVerify() {
    if (_formKey.currentState!.validate()) {
      // Očistit kód - odstranit mezery a zajistit, že je to přesně 6 číslic
      final code = _codeController.text.trim().replaceAll(RegExp(r'[^0-9]'), '');
      
      if (code.length != 6) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kód musí být přesně 6 číslic'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      
      context.read<AuthBloc>().add(
            VerifyCodeRequested(
              email: widget.email,
              code: code,
            ),
          );
    }
  }
  
  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }
}

