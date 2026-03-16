import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io' show Platform;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'core/database/database_helper.dart';
import 'core/api/api_service.dart';
import 'core/utils/notification_service.dart';
import 'core/constants/app_constants.dart';
import 'data/datasources/category_local_datasource.dart';
import 'data/datasources/transaction_local_datasource.dart';
import 'data/repositories/category_repository.dart';
import 'data/repositories/transaction_repository.dart';
import 'bloc/auth/auth_bloc.dart';
import 'bloc/auth/auth_event.dart';
import 'bloc/auth/auth_state.dart';
import 'bloc/onboarding/onboarding_bloc.dart';
import 'bloc/category/category_bloc.dart';
import 'bloc/category/category_event.dart';
import 'bloc/transaction/transaction_bloc.dart';
import 'bloc/transaction/transaction_event.dart';
import 'bloc/transaction/transaction_state.dart';
import 'bloc/sync/sync_bloc.dart';
import 'core/utils/budget_checker.dart';
import 'presentation/screens/splash/splash_screen.dart';
import 'presentation/screens/onboarding/onboarding_screen.dart';
import 'presentation/screens/auth/phone_input_screen.dart';
import 'presentation/screens/home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Need this for desktop platforms, mobile works out of the box
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  
  // Setup local database before app starts
  await DatabaseHelper.instance.database;
  
  // Initialize notification service for budget alerts
  await NotificationService().initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Setting up dependency injection - repositories and data sources
    return MultiRepositoryProvider(
      providers: [
        // Core services
        RepositoryProvider<DatabaseHelper>(
          create: (_) => DatabaseHelper.instance,
        ),
        RepositoryProvider<ApiService>(
          create: (_) => ApiService(),
        ),
        // Data sources for local storage
        RepositoryProvider<CategoryLocalDataSource>(
          create: (context) => CategoryLocalDataSource(
            context.read<DatabaseHelper>(),
          ),
        ),
        RepositoryProvider<TransactionLocalDataSource>(
          create: (context) => TransactionLocalDataSource(
            context.read<DatabaseHelper>(),
          ),
        ),
        // Repositories that handle both local and remote data
        RepositoryProvider<CategoryRepository>(
          create: (context) => CategoryRepository(
            localDataSource: context.read<CategoryLocalDataSource>(),
            apiService: context.read<ApiService>(),
          ),
        ),
        RepositoryProvider<TransactionRepository>(
          create: (context) => TransactionRepository(
            localDataSource: context.read<TransactionLocalDataSource>(),
            apiService: context.read<ApiService>(),
          ),
        ),
        // Budget checker for monitoring expenses
        RepositoryProvider<BudgetChecker>(
          create: (context) => BudgetChecker(
            transactionRepository: context.read<TransactionRepository>(),
            notificationService: NotificationService(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          // Onboarding flow
          BlocProvider<OnboardingBloc>(
            create: (_) => OnboardingBloc(),
          ),
          // Auth bloc - check if user is already logged in on startup
          BlocProvider<AuthBloc>(
            create: (context) => AuthBloc(
              apiService: context.read<ApiService>(),
            )..add(AuthCheckStatus()),
          ),
          // Load categories on app start
          BlocProvider<CategoryBloc>(
            create: (context) => CategoryBloc(
              repository: context.read<CategoryRepository>(),
            )..add(CategoryLoadAll()),
          ),
          // Transaction bloc with budget monitoring
          BlocProvider<TransactionBloc>(
            create: (context) {
              final bloc = TransactionBloc(
                repository: context.read<TransactionRepository>(),
              );
              final budgetChecker = context.read<BudgetChecker>();
              
              // Auto-check budget whenever transactions are loaded
              bloc.stream.listen((state) {
                if (state is TransactionLoaded) {
                  budgetChecker.checkBudgetLimit();
                }
              });
              
              // Load recent transactions on startup
              bloc.add(TransactionLoadRecent());
              return bloc;
            },
          ),
          // Sync bloc for syncing data with server
          BlocProvider<SyncBloc>(
            create: (context) => SyncBloc(
              categoryRepository: context.read<CategoryRepository>(),
              transactionRepository: context.read<TransactionRepository>(),
            ),
          ),
        ],
        child: MaterialApp(
          title: 'Expense Manager',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: AppConstants.primaryBlue),
            useMaterial3: true,
          ),
          home: const SplashScreen(),
          routes: {
            '/splash': (_) => const SplashScreen(),
            '/onboarding': (_) => const OnboardingScreen(),
            '/auth': (_) => const PhoneInputScreen(),
            '/home': (_) => const HomeScreen(),
          },
        ),
      ),
    );
  }
}

