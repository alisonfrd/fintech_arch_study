import 'package:fintech55_study/features/transactions/data/transaction_model.dart';
import 'package:fintech55_study/features/transactions/presentation/transactions_viewmodel.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

class TransactionPage extends StatefulWidget {
  const TransactionPage({super.key});

  @override
  State<TransactionPage> createState() => _TransactionPageState();
}

class _TransactionPageState extends State<TransactionPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final vm = context.read<TransactionsViewModel>();
      vm.loadFirstPage.execute();
      vm.loadBalance.execute();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TransactionsViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transações'),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(58),
          child: Padding(
            padding: const EdgeInsets.only(left: 16.0, right: 16, bottom: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Saldo : R\$ ${(vm.balanceCents / 100).toStringAsFixed(2)}',
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('tx_fab'),
        onPressed: () => showModalBottomSheet(
          context: context,
          builder: (context) => const _CreateTxSheet(),
          isScrollControlled: true,
        ),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          ListenableBuilder(
            listenable: vm.loadFirstPage,
            builder: (context, _) {
              if (vm.loadFirstPage.running && vm.items.isEmpty) {
                return const LinearProgressIndicator();
              }
              if (vm.loadFirstPage.exception != null && vm.items.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Erro: ${vm.loadFirstPage.exception}'),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n.metrics.pixels >= n.metrics.maxScrollExtent - 200) {
                  if (!vm.loadMore.running && vm.hasMore) {
                    vm.loadMore.execute();
                  }
                }
                return false;
              },
              child: ListView.separated(
                itemCount: vm.items.length + (vm.hasMore ? 1 : 0),
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  if (i >= vm.items.length) {
                    return ListenableBuilder(
                      listenable: vm.loadMore,
                      builder: (context, _) => Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: vm.loadMore.running
                              ? const CircularProgressIndicator()
                              : const Text('Carregar mais...'),
                        ),
                      ),
                    );
                  }
                  final tx = vm.items[i];
                  return _TxTile(tx: tx);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TxTile extends StatelessWidget {
  const _TxTile({super.key, required this.tx});
  final TransactionModel tx;

  @override
  Widget build(BuildContext context) {
    final sign = tx.type == TransactionType.expense ? '-' : '+';
    final value = '${sign}R\$ ${(tx.amountCents / 100).toStringAsFixed(2)}';

    return ListTile(
      title: Text(tx.category),
      subtitle: Text(
        tx.note.isEmpty ? tx.createdAt.toIso8601String() : tx.note,
      ),
      trailing: Text(value),
    );
  }
}

class _CreateTxSheet extends StatefulWidget {
  const _CreateTxSheet();

  @override
  State<_CreateTxSheet> createState() => _CreateTxSheetState();
}

class _CreateTxSheetState extends State<_CreateTxSheet> {
  TransactionType type = TransactionType.expense;
  final amount = TextEditingController();
  final category = TextEditingController(text: 'Geral');
  final note = TextEditingController();

  @override
  void dispose() {
    amount.dispose();
    category.dispose();
    note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.read<TransactionsViewModel>();

    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: ListenableBuilder(
        listenable: vm.create,
        builder: (context, _) {
          final err = vm.create.exception;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: SegmentedButton<TransactionType>(
                      segments: const [
                        ButtonSegment(
                          value: TransactionType.expense,
                          label: Text('Despesa'),
                        ),
                        ButtonSegment(
                          value: TransactionType.income,
                          label: Text('Receita'),
                        ),
                      ],
                      selected: {type},
                      onSelectionChanged: (s) => setState(() => type = s.first),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('tx_amount'),
                controller: amount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Valor (ex: 12.34)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key: const Key('tx_catogory'),
                controller: category,
                decoration: const InputDecoration(labelText: 'Categoria'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: note,
                decoration: const InputDecoration(labelText: 'Descrição'),
              ),
              const SizedBox(height: 12),
              if (err != null)
                Text('Erro: $err', style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  key: const Key('tx_save'),
                  onPressed: vm.create.running
                      ? null
                      : () async {
                          final v = double.tryParse(
                            amount.text.replaceAll(',', '.'),
                          );
                          final cents = v == null ? null : (v * 100).round();
                          if (cents == null || cents <= 0) return;

                          await vm.create.execute(
                            CreateTxParams(
                              type: type,
                              amountCents: cents,
                              category: category.text.trim(),
                              note: note.text.trim(),
                            ),
                          );

                          if (vm.create.exception == null && context.mounted) {
                            Navigator.pop(context);
                          }
                        },
                  child: vm.create.running
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Salvar'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
