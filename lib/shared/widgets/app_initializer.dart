import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/di/injection.dart';
import '../../features/transactions/data/datasources/transaction_local_datasource.dart';
import '../../features/categories/data/datasources/category_local_datasource.dart';
import '../../features/settings/data/datasources/settings_local_datasource.dart';
import '../../features/profile/data/datasources/user_local_datasource.dart';
import '../../features/cards/data/services/hive_service.dart';
import '../../features/transactions/domain/services/background_recurring_service.dart';
import '../../features/transactions/presentation/bloc/transaction_bloc.dart';
import '../../features/transactions/presentation/bloc/transaction_event.dart';
import '../../features/categories/presentation/bloc/category_bloc.dart';
import '../../features/categories/presentation/bloc/category_event.dart';
import '../../features/settings/presentation/bloc/settings_bloc.dart';
import '../../features/settings/presentation/bloc/settings_event.dart';
import '../../features/profile/presentation/bloc/user_bloc.dart';
import '../../features/profile/presentation/bloc/user_event.dart';
import '../../features/cards/presentation/cubit/bank_cubit.dart';
import '../../features/cards/presentation/cubit/card_cubit.dart';
import '../../features/home/presentation/pages/home_page.dart';
import 'app_logo.dart';

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  bool _isInitialized = false;
  String _status = 'Inicializando...';

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      setState(() {
        _status = 'Configurando servicios...';
      });

      // Initialize cards service with error handling
      try {
        await HiveService.init();
      } catch (e) {
        print('Error initializing Hive service: $e');
        // Continuar sin el servicio de cards si hay problemas
      }

      setState(() {
        _status = 'Cargando datos...';
      });

      // Initialize data sources with error handling
      try {
        final transactionDataSource = getIt<TransactionLocalDataSource>();
        final categoryDataSource = getIt<CategoryLocalDataSource>();
        final settingsDataSource = getIt<SettingsLocalDataSource>();
        final userDataSource = getIt<UserLocalDataSource>();
        
        await transactionDataSource.init();
        await categoryDataSource.init();
        await settingsDataSource.init();
        await userDataSource.init();
      } catch (e) {
        print('Error initializing data sources: $e');
        // Continuar con la aplicación aunque haya errores de inicialización
      }

      setState(() {
        _status = 'Iniciando servicios en segundo plano...';
      });

      // Start background recurring service
      try {
        final backgroundService = getIt<BackgroundRecurringService>();
        backgroundService.start();
      } catch (e) {
        print('Error starting background service: $e');
      }

      setState(() {
        _status = 'Cargando transacciones...';
      });

      // Load initial data
      if (mounted) {
        context.read<TransactionBloc>().add(LoadTransactions());
        context.read<CategoryBloc>().add(LoadCategories());
        context.read<SettingsBloc>().add(LoadSettings());
        context.read<UserBloc>().add(LoadUser());
        context.read<BankCubit>().loadBanks();
        context.read<CardCubit>().loadCards();
      }

      setState(() {
        _isInitialized = true;
      });
    } catch (e) {
      print('Error during app initialization: $e');
      setState(() {
        _status = 'Error en la inicialización';
        _isInitialized = true; // Continuar aunque haya errores
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitialized) {
      return const HomePage();
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF3B82F6),
              const Color(0xFF1D4ED8),
              const Color(0xFF1E40AF),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo
              const AppLogo(
                size: 100,
                withBackground: true,
                borderRadius: 25,
              ),
              
              const SizedBox(height: 30),
              
              // Status text
              Text(
                _status,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Loading indicator
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                strokeWidth: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
