import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../bloc/transaction/transaction_bloc.dart';
import '../../../bloc/transaction/transaction_event.dart';
import '../../../bloc/transaction/transaction_state.dart';
import '../../../core/constants/app_constants.dart';
import '../../widgets/transaction_card.dart';
import '../../widgets/shimmer_loader.dart';

class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      appBar: AppBar(
        title: const Text('All Transactions'),
      ),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state is TransactionLoading) {
            return const ShimmerListLoader();
          }

          if (state is TransactionLoaded) {
            if (state.transactions.isEmpty) {
              return const Center(
                child: Text('No transactions found'),
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<TransactionBloc>().add(TransactionLoadAll());
              },
              child: ListView.builder(
                itemCount: state.transactions.length,
                itemBuilder: (context, index) {
                  final transaction = state.transactions[index];
                  return TransactionCard(
                    transaction: transaction,
                    onDelete: () {
                      context.read<TransactionBloc>().add(
                            TransactionDelete(transaction.id),
                          );
                    },
                  );
                },
              ),
            );
          }

          if (state is TransactionError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${state.message}'),
                  ElevatedButton(
                    onPressed: () {
                      context.read<TransactionBloc>().add(TransactionLoadAll());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return const Center(child: Text('No data'));
        },
      ),
    );
  }
}

