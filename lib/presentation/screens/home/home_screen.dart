import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../bloc/transaction/transaction_bloc.dart';
import '../../../bloc/transaction/transaction_event.dart';
import '../../../bloc/transaction/transaction_state.dart';
import '../../../bloc/sync/sync_bloc.dart';
import '../../../bloc/sync/sync_event.dart';
import '../../../bloc/sync/sync_state.dart';
import '../../../bloc/auth/auth_bloc.dart';
import '../../../bloc/auth/auth_event.dart';
import '../../../core/constants/app_constants.dart';
import '../../widgets/transaction_card.dart';
import '../transactions/transactions_screen.dart';
import '../categories/categories_screen.dart';
import '../settings/settings_screen.dart';
import 'add_transaction_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _nickname = 'User';
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadNickname();
  }

  Future<void> _loadNickname() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nickname = prefs.getString(AppConstants.keyNickname) ?? 'User';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.backgroundColor,
      body: SafeArea(
        child: BlocListener<SyncBloc, SyncState>(
          listener: (context, state) {
            if (state is SyncSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: AppConstants.primaryGreen,
                ),
              );
              context.read<TransactionBloc>().add(TransactionLoadRecent());
            } else if (state is SyncError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          child: BlocBuilder<TransactionBloc, TransactionState>(
            builder: (context, state) {
              if (state is TransactionLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is TransactionLoaded) {
                final monthlyExpense = state.monthlyExpense;
                final monthlyLimit = AppConstants.defaultBudgetLimit;
                final remaining = monthlyLimit - monthlyExpense;
                final remainingPercent = remaining > 0 
                    ? ((remaining / monthlyLimit) * 100).round()
                    : 0;
                final spentPercent = ((monthlyExpense / monthlyLimit) * 100).clamp(0, 100);

                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<TransactionBloc>().add(TransactionLoadRecent());
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Welcome Section
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                          child: Text(
                            '👋 Welcome, $_nickname!',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        // Summary Cards
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Row(
                            children: [
                              Expanded(
                                child: _SummaryCard(
                                  title: 'Total Income',
                                  amount: state.totalIncome,
                                  color: AppConstants.primaryGreen,
                                  icon: Icons.arrow_downward,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _SummaryCard(
                                  title: 'Total Expense',
                                  amount: state.totalExpense,
                                  color: Colors.red,
                                  icon: Icons.arrow_upward,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Monthly Limit Section
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'MONTHLY LIMIT',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '₹${monthlyExpense.toStringAsFixed(0)} / ₹${monthlyLimit.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: (monthlyExpense / monthlyLimit).clamp(0.0, 1.0),
                                  minHeight: 8,
                                  backgroundColor: Colors.white.withOpacity(0.2),
                                  valueColor: const AlwaysStoppedAnimation<Color>(AppConstants.primaryGreen),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$remainingPercent% Remaining',
                                style: const TextStyle(
                                  color: AppConstants.primaryGreen,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),

                        // Recent Transactions Section
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24.0),
                          child: const Text(
                            'Recent Transactions',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        if (state.transactions.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(32.0),
                            child: Center(
                              child: Text(
                                'No transactions yet',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          )
                        else
                          ...state.transactions.map(
                            (transaction) => TransactionCard(
                              transaction: transaction,
                              onDelete: () {
                                context.read<TransactionBloc>().add(
                                      TransactionDelete(transaction.id),
                                    );
                              },
                            ),
                          ),

                        const SizedBox(height: 100), // Space for FAB
                      ],
                    ),
                  ),
                );
              }

              if (state is TransactionError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Error: ${state.message}',
                        style: const TextStyle(color: Colors.white),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          context.read<TransactionBloc>().add(
                                TransactionLoadRecent(),
                              );
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              return const Center(
                child: Text(
                  'No data',
                  style: TextStyle(color: Colors.white),
                ),
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            backgroundColor: Colors.transparent,
            isScrollControlled: true,
            builder: (context) => const AddTransactionDialog(),
          );
        },
        backgroundColor: AppConstants.primaryGreen,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppConstants.backgroundColor,
          boxShadow: [
            BoxShadow(
              color: AppConstants.backgroundColor.withOpacity(0.3),
              blurRadius: 10,
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(30),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _NavItem(
                    icon: Icons.pie_chart,
                    isActive: _selectedIndex == 0,
                    onTap: () => setState(() => _selectedIndex = 0),
                  ),
                  _NavItem(
                    icon: Icons.refresh,
                    isActive: _selectedIndex == 1,
                    onTap: () {
                      setState(() => _selectedIndex = 1);
                      context.read<SyncBloc>().add(SyncStart());
                    },
                  ),
                  _NavItem(
                    icon: Icons.person,
                    isActive: _selectedIndex == 2,
                    onTap: () {
                      setState(() => _selectedIndex = 2);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const SettingsScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    // Use specific gradients for Total Income and Total Expense cards
    final isIncomeCard = title == 'Total Income';
    final isExpenseCard = title == 'Total Expense';
    
    // Lighter color should be at top, so we reverse the gradient colors
    final gradientColors = isIncomeCard
        ? [
            AppConstants.incomeGradientEnd, // Lighter green at top
            AppConstants.incomeGradientStart, // Darker green at bottom
          ]
        : isExpenseCard
            ? [
                AppConstants.expenseGradientEnd, // Lighter red at top
                AppConstants.expenseGradientStart, // Darker red at bottom
              ]
            : [
                color,
                color.withOpacity(0.8),
              ];
    
    // Border color is the lighter color (first color in gradient)
    final borderColor = isIncomeCard
        ? AppConstants.incomeGradientEnd
        : isExpenseCard
            ? AppConstants.expenseGradientEnd
            : color;
    
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradientColors,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 24),
              const SizedBox(width: 8),
              Text(
                '₹${amount.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: isActive ? AppConstants.primaryBlue : Colors.transparent,
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
      ),
    );
  }
}
