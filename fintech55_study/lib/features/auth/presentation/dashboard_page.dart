import 'package:fintech55_study/features/auth/presentation/session_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.read<SessionViewmodel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          ListenableBuilder(
            listenable: vm.signOut,
            builder: (context, child) {
              return IconButton(
                onPressed: vm.signOut.running
                    ? null
                    : () => vm.signOut.execute(),
                icon: Icon(Icons.logout),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          const Center(child: Text('Fintech Study - Guideline Mode')),
          FilledButton(
            key: const Key('go_transactions'),
            onPressed: () => context.go('/transactions'),
            child: Text('Ir para transações'),
          ),
        ],
      ),
    );
  }
}
