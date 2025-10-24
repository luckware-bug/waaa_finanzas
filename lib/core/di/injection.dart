import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'injection.config.dart';
import '../../features/cards/data/repositories/bank_repository_impl.dart';
import '../../features/cards/data/repositories/card_repository_impl.dart';
import '../../features/cards/domain/repositories/bank_repository.dart';
import '../../features/cards/domain/repositories/card_repository.dart';
import '../../features/cards/presentation/cubit/bank_cubit.dart';
import '../../features/cards/presentation/cubit/card_cubit.dart';
import '../../features/transactions/domain/services/recurring_transaction_executor.dart';
import '../../features/transactions/domain/services/background_recurring_service.dart';
import '../../core/utils/balance_validator.dart';
import '../../features/transactions/domain/repositories/transaction_repository.dart';

final getIt = GetIt.instance;

@InjectableInit()
void configureDependencies() {
  getIt.init();
  _registerCardsDependencies();
}

void _registerCardsDependencies() {
  // Repositories
  getIt.registerLazySingleton<BankRepository>(
    () => BankRepositoryImpl(),
  );
  
  getIt.registerLazySingleton<CardRepository>(
    () => CardRepositoryImpl(),
  );

  // Cubits
  getIt.registerFactory<BankCubit>(
    () => BankCubit(getIt<BankRepository>()),
  );
  
  getIt.registerFactory<CardCubit>(
    () => CardCubit(getIt<CardRepository>()),
  );
  
  // Recurring transaction services
  getIt.registerLazySingleton<RecurringTransactionExecutor>(
    () => RecurringTransactionExecutor(getIt<TransactionRepository>(), getIt<BalanceValidator>()),
  );
  
  getIt.registerLazySingleton<BackgroundRecurringService>(
    () => BackgroundRecurringService(getIt<RecurringTransactionExecutor>()),
  );
}
