// All API endpoints in one place - easy to update if backend changes
class ApiConstants {
  static const String baseUrl = 'https://appskilltest.zybotech.in';
  
  // Auth endpoints
  static const String sendOtp = '/auth/send-otp/';
  static const String createAccount = '/auth/create-account/';
  
  // Category endpoints
  static const String getCategories = '/categories/';
  static const String addCategories = '/categories/add/';
  static const String deleteCategories = '/categories/delete/';
  
  // Transaction endpoints
  static const String getTransactions = '/transactions/';
  static const String addTransactions = '/transactions/add/';
  static const String deleteTransactions = '/transactions/delete/';
}

