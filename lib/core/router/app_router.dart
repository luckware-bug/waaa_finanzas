import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/transactions/presentation/pages/add_transaction_page.dart';
import '../../features/transactions/domain/entities/transaction.dart';
import '../../features/categories/presentation/pages/categories_list_page.dart';
import '../../features/categories/presentation/pages/add_category_page.dart';
import '../../features/categories/domain/entities/category.dart';
import '../../features/settings/presentation/pages/combined_settings_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/cards/presentation/pages/cards_list_page.dart';
import '../../features/cards/presentation/pages/add_edit_card_page.dart';
import '../../features/cards/domain/entities/card.dart' as CardEntity;
import '../../features/transactions/presentation/pages/recurring_transactions_page.dart';
import '../../features/transactions/presentation/pages/add_recurring_transaction_page.dart';
import '../../features/transactions/presentation/pages/pending_transactions_page.dart';
import '../../features/reports/presentation/pages/reports_page.dart';
import '../../features/reports/presentation/pages/daily_report_page.dart';
import '../../features/reports/presentation/pages/weekly_report_page.dart';
import '../../features/reports/presentation/pages/monthly_report_page.dart';
import '../../features/reports/presentation/pages/yearly_report_page.dart';
import '../../shared/pages/development_page.dart';
import '../../shared/widgets/splash_screen.dart';
import '../../shared/widgets/app_initializer.dart';

class AppRouter {
  static const String splash = '/splash';
  static const String home = '/';
  static const String addTransaction = '/add-transaction';
  static const String editTransaction = '/edit-transaction';
  static const String categories = '/categories';
  static const String addCategory = '/add-category';
  static const String editCategory = '/edit-category';
  static const String settings = '/settings';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String cards = '/cards';
  static const String addCard = '/add-card';
  static const String editCard = '/edit-card';
  static const String recurringTransactions = '/recurring-transactions';
  static const String addRecurringTransaction = '/add-recurring-transaction';
  static const String editRecurringTransaction = '/edit-recurring-transaction';
  static const String pendingTransactions = '/pending-transactions';
  static const String reports = '/reports';
  static const String dailyReport = '/daily-report';
  static const String weeklyReport = '/weekly-report';
  static const String monthlyReport = '/monthly-report';
  static const String yearlyReport = '/yearly-report';
  
  // Rutas de desarrollo
  static const String notifications = '/notifications';
  static const String privacy = '/privacy';
  static const String help = '/help';
  static const String complaints = '/complaints';

  static final GoRouter router = GoRouter(
    initialLocation: splash,
    routes: [
      GoRoute(
        path: splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: home,
        name: 'home',
        builder: (context, state) => const AppInitializer(),
      ),
      GoRoute(
        path: addTransaction,
        name: 'add-transaction',
        builder: (context, state) {
          final transactionType = state.extra as TransactionType?;
          return AddTransactionPage(transactionType: transactionType);
        },
      ),
      GoRoute(
        path: editTransaction,
        name: 'edit-transaction',
        builder: (context, state) {
          final transaction = state.extra as Transaction?;
          return AddTransactionPage(transaction: transaction);
        },
      ),
      GoRoute(
        path: addCategory,
        name: 'add-category',
        builder: (context, state) => const AddCategoryPage(),
      ),
      GoRoute(
        path: editCategory,
        name: 'edit-category',
        builder: (context, state) {
          final category = state.extra as Category?;
          return AddCategoryPage(category: category);
        },
      ),
      GoRoute(
        path: categories,
        name: 'categories',
        builder: (context, state) => const CategoriesListPage(),
      ),
      GoRoute(
        path: settings,
        name: 'settings',
        builder: (context, state) => const CombinedSettingsPage(),
      ),
      GoRoute(
        path: profile,
        name: 'profile',
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: editProfile,
        name: 'edit-profile',
        builder: (context, state) => const EditProfilePage(),
      ),
      GoRoute(
        path: cards,
        name: 'cards',
        builder: (context, state) => const CardsListPage(),
      ),
      GoRoute(
        path: addCard,
        name: 'add-card',
        builder: (context, state) => const AddEditCardPage(),
      ),
      GoRoute(
        path: editCard,
        name: 'edit-card',
        builder: (context, state) {
          final card = state.extra as CardEntity.Card?;
          return AddEditCardPage(card: card);
        },
      ),
      GoRoute(
        path: recurringTransactions,
        name: 'recurring-transactions',
        builder: (context, state) => const RecurringTransactionsPage(),
      ),
      GoRoute(
        path: addRecurringTransaction,
        name: 'add-recurring-transaction',
        builder: (context, state) => const AddRecurringTransactionPage(),
      ),
      GoRoute(
        path: '$editRecurringTransaction/:id',
        name: 'edit-recurring-transaction',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return AddRecurringTransactionPage(transactionId: id);
        },
      ),
      GoRoute(
        path: pendingTransactions,
        name: 'pending-transactions',
        builder: (context, state) => const PendingTransactionsPage(),
      ),
      
      // Rutas de reportes
      GoRoute(
        path: reports,
        name: 'reports',
        builder: (context, state) => const ReportsMainPage(),
      ),
      GoRoute(
        path: dailyReport,
        name: 'daily-report',
        builder: (context, state) => const DailyReportPage(),
      ),
      GoRoute(
        path: weeklyReport,
        name: 'weekly-report',
        builder: (context, state) => const WeeklyReportPage(),
      ),
      GoRoute(
        path: monthlyReport,
        name: 'monthly-report',
        builder: (context, state) => const MonthlyReportPage(),
      ),
      GoRoute(
        path: yearlyReport,
        name: 'yearly-report',
        builder: (context, state) => const YearlyReportPage(),
      ),
      
      // Rutas de desarrollo
      GoRoute(
        path: notifications,
        name: 'notifications',
        builder: (context, state) => const DevelopmentPage(
          featureName: 'Notificaciones',
          description: 'Configura tus preferencias de notificaciones para estar al día con tus finanzas.',
        ),
      ),
      GoRoute(
        path: privacy,
        name: 'privacy',
        builder: (context, state) => const DevelopmentPage(
          featureName: 'Privacidad y Seguridad',
          description: 'Gestiona la privacidad de tus datos y configura las opciones de seguridad de tu cuenta.',
        ),
      ),
      GoRoute(
        path: help,
        name: 'help',
        builder: (context, state) => const DevelopmentPage(
          featureName: 'Ayuda y Soporte',
          description: 'Encuentra respuestas a tus preguntas y obtén soporte técnico cuando lo necesites.',
        ),
      ),
      GoRoute(
        path: complaints,
        name: 'complaints',
        builder: (context, state) => const DevelopmentPage(
          featureName: 'Enviar Quejas',
          description: 'Reporta problemas o envía sugerencias para mejorar la aplicación.',
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Página no encontrada',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text('La ruta "${state.uri}" no existe'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go(home),
              child: const Text('Ir al inicio'),
            ),
          ],
        ),
      ),
    ),
  );
}