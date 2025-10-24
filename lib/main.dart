import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/di/injection.dart';
import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'shared/theme/app_theme.dart';
import 'shared/providers/theme_provider.dart';
import 'features/transactions/data/models/transaction_model.dart';
import 'features/categories/data/models/category_model.dart';
import 'features/settings/data/models/financial_settings_model.dart';
import 'features/settings/presentation/bloc/settings_state.dart';
import 'features/profile/data/models/user_model.dart';
import 'features/cards/data/services/hive_service.dart';
import 'features/transactions/domain/entities/transaction.dart';
import 'features/transactions/data/datasources/transaction_local_datasource.dart';
import 'features/categories/data/datasources/category_local_datasource.dart';
import 'features/settings/data/datasources/settings_local_datasource.dart';
import 'features/profile/data/datasources/user_local_datasource.dart';
import 'features/transactions/presentation/bloc/transaction_bloc.dart';
import 'features/categories/presentation/bloc/category_bloc.dart';
import 'features/settings/presentation/bloc/settings_bloc.dart';
import 'features/profile/presentation/bloc/user_bloc.dart';
import 'features/cards/presentation/cubit/bank_cubit.dart';
import 'features/cards/presentation/cubit/card_cubit.dart';
import 'features/transactions/domain/services/background_recurring_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize date formatting for Spanish
  await initializeDateFormatting('es_ES', null);
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register Hive adapters
  Hive.registerAdapter(TransactionTypeAdapter());
  Hive.registerAdapter(TransactionModelAdapter());
  Hive.registerAdapter(CategoryModelAdapter());
  Hive.registerAdapter(FinancialSettingsModelAdapter());
  Hive.registerAdapter(UserModelAdapter());
  
  // Configure dependency injection
  configureDependencies();
  
  runApp(const WaaaFinanzasApp());
}

class WaaaFinanzasApp extends StatelessWidget {
  const WaaaFinanzasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) => getIt<TransactionBloc>(),
              ),
              BlocProvider(
                create: (context) => getIt<CategoryBloc>(),
              ),
              BlocProvider(
                create: (context) => getIt<SettingsBloc>(),
              ),
              BlocProvider(
                create: (context) => getIt<UserBloc>(),
              ),
              BlocProvider(
                create: (context) => getIt<BankCubit>(),
              ),
              BlocProvider(
                create: (context) => getIt<CardCubit>(),
              ),
            ],
            child: BlocListener<SettingsBloc, SettingsState>(
              listener: (context, state) {
                if (state is SettingsLoaded) {
                  themeProvider.updateFromSettings(state.settings);
                } else if (state is SettingsUpdated) {
                  themeProvider.updateFromSettings(state.settings);
                }
              },
              child: MaterialApp.router(
                title: AppConstants.appName,
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeProvider.themeMode,
                routerConfig: AppRouter.router,
                debugShowCheckedModeBanner: false,
              ),
            ),
          );
        },
      ),
    );
  }
}

