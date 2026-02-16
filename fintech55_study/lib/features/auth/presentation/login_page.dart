import 'package:fintech55_study/features/auth/presentation/login_params.dart';
import 'package:fintech55_study/features/auth/presentation/login_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LoginViewmodel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListenableBuilder(
          listenable: vm.signIn,
          builder: (context, child) {
            final err = vm.signIn.exception;

            return Column(
              children: [
                TextField(
                  key: const Key('login_email'),
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const Key('login_password'),
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Senha'),
                ),
                const SizedBox(height: 16),
                if (err != null)
                  Text('Falha: $err', style: TextStyle(color: Colors.red)),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    key: const Key('login_submit'),
                    onPressed: vm.signIn.running
                        ? null
                        : () => vm.signIn.execute(
                            LoginParams(
                              email: _emailController.text.trim(),
                              password: _passwordController.text,
                            ),
                          ),
                    child: vm.signIn.running
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(),
                          )
                        : const Text('Entrar'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
