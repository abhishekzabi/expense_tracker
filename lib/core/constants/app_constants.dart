import 'package:flutter/material.dart';

class AppConstants {
  // SharedPreferences keys
  static const String keyToken = 'auth_token';
  static const String keyNickname = 'nickname';
  static const String keyPhone = 'phone';
  static const String keyOnboardingCompleted = 'onboarding_completed';
  
  // Database
  static const String databaseName = 'expense_manager.db';
  static const int databaseVersion = 1;
  
  // Budget
  static const double defaultBudgetLimit = 1000.0;
  
  // UI
  static const int recentTransactionsLimit = 10;
  
  // App primary color - rgba(49, 46, 203, 1)
  static const Color primaryBlue = Color(0xFF312ECB);
  
  // App background color - rgba(18, 18, 18, 1)
  static const Color backgroundColor = Color(0xFF121212);
  
  // App green color - rgba(29, 197, 51, 1)
  static const Color primaryGreen = Color(0xFF1DC533);
  
  // Income gradient colors
  static const Color incomeGradientStart = Color(0xFF031C00); // rgba(3, 28, 0, 1)
  static const Color incomeGradientEnd = Color(0xFF0F8300); // rgba(15, 131, 0, 1)
  
  // Expense gradient colors
  static const Color expenseGradientStart = Color(0xFF250000); // rgba(37, 0, 0, 1)
  static const Color expenseGradientEnd = Color(0xFFB50303); // rgba(181, 3, 3, 1)
}

