import '../../data/repositories/transaction_repository.dart';
import '../../core/constants/app_constants.dart';
import 'notification_service.dart';

class BudgetChecker {
  final TransactionRepository transactionRepository;
  final NotificationService notificationService;
  double _budgetLimit = AppConstants.defaultBudgetLimit;

  BudgetChecker({
    required this.transactionRepository,
    required this.notificationService,
  });

  void setBudgetLimit(double limit) {
    _budgetLimit = limit;
  }

  Future<void> checkBudgetLimit() async {
    try {
      final monthlyExpense = await transactionRepository.getMonthlyExpense();
      if (monthlyExpense > _budgetLimit) {
        await notificationService.showBudgetLimitNotification();
      }
    } catch (e) {
      // Silently handle errors
      // Budget check failures are non-critical
    }
  }
}

