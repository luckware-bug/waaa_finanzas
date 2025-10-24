// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:waaa_finanzas/core/network/dio_client.dart' as _i214;
import 'package:waaa_finanzas/core/utils/balance_validator.dart' as _i527;
import 'package:waaa_finanzas/features/categories/data/datasources/category_local_datasource.dart'
    as _i745;
import 'package:waaa_finanzas/features/categories/data/datasources/category_local_datasource_fixed.dart'
    as _i296;
import 'package:waaa_finanzas/features/categories/data/repositories/category_repository_impl.dart'
    as _i321;
import 'package:waaa_finanzas/features/categories/data/services/dual_category_initializer.dart'
    as _i523;
import 'package:waaa_finanzas/features/categories/domain/repositories/category_repository.dart'
    as _i479;
import 'package:waaa_finanzas/features/categories/domain/usecases/add_category.dart'
    as _i24;
import 'package:waaa_finanzas/features/categories/domain/usecases/delete_category.dart'
    as _i486;
import 'package:waaa_finanzas/features/categories/domain/usecases/get_categories.dart'
    as _i649;
import 'package:waaa_finanzas/features/categories/domain/usecases/update_category.dart'
    as _i742;
import 'package:waaa_finanzas/features/categories/presentation/bloc/category_bloc.dart'
    as _i491;
import 'package:waaa_finanzas/features/profile/data/datasources/user_local_datasource.dart'
    as _i911;
import 'package:waaa_finanzas/features/profile/data/repositories/user_repository_impl.dart'
    as _i504;
import 'package:waaa_finanzas/features/profile/domain/repositories/user_repository.dart'
    as _i630;
import 'package:waaa_finanzas/features/profile/domain/usecases/get_user.dart'
    as _i832;
import 'package:waaa_finanzas/features/profile/domain/usecases/update_profile_image.dart'
    as _i337;
import 'package:waaa_finanzas/features/profile/domain/usecases/update_user.dart'
    as _i614;
import 'package:waaa_finanzas/features/profile/presentation/bloc/user_bloc.dart'
    as _i30;
import 'package:waaa_finanzas/features/settings/data/datasources/settings_local_datasource.dart'
    as _i753;
import 'package:waaa_finanzas/features/settings/data/repositories/settings_repository_impl.dart'
    as _i457;
import 'package:waaa_finanzas/features/settings/domain/repositories/settings_repository.dart'
    as _i1026;
import 'package:waaa_finanzas/features/settings/presentation/bloc/settings_bloc.dart'
    as _i371;
import 'package:waaa_finanzas/features/transactions/data/datasources/transaction_local_datasource.dart'
    as _i557;
import 'package:waaa_finanzas/features/transactions/data/repositories/transaction_repository_impl.dart'
    as _i129;
import 'package:waaa_finanzas/features/transactions/domain/repositories/transaction_repository.dart'
    as _i706;
import 'package:waaa_finanzas/features/transactions/domain/usecases/add_transaction.dart'
    as _i378;
import 'package:waaa_finanzas/features/transactions/domain/usecases/delete_transaction.dart'
    as _i630;
import 'package:waaa_finanzas/features/transactions/domain/usecases/get_category_name.dart'
    as _i503;
import 'package:waaa_finanzas/features/transactions/domain/usecases/get_transactions.dart'
    as _i1031;
import 'package:waaa_finanzas/features/transactions/domain/usecases/update_transaction.dart'
    as _i925;
import 'package:waaa_finanzas/features/transactions/presentation/bloc/transaction_bloc.dart'
    as _i499;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    gh.singleton<_i214.DioClient>(() => _i214.DioClient());
    gh.lazySingleton<_i745.CategoryLocalDataSource>(
        () => _i745.CategoryLocalDataSourceImpl());
    gh.lazySingleton<_i557.TransactionLocalDataSource>(
        () => _i557.TransactionLocalDataSourceImpl());
    gh.lazySingleton<_i911.UserLocalDataSource>(
        () => _i911.UserLocalDataSourceImpl());
    gh.lazySingleton<_i296.CategoryLocalDataSource>(
        () => _i296.CategoryLocalDataSourceImpl());
    gh.lazySingleton<_i479.CategoryRepository>(() =>
        _i321.CategoryRepositoryImpl(gh<_i745.CategoryLocalDataSource>()));
    gh.lazySingleton<_i753.SettingsLocalDataSource>(
        () => _i753.SettingsLocalDataSourceImpl());
    gh.lazySingleton<_i706.TransactionRepository>(() =>
        _i129.TransactionRepositoryImpl(
            gh<_i557.TransactionLocalDataSource>()));
    gh.factory<_i24.AddCategory>(
        () => _i24.AddCategory(gh<_i479.CategoryRepository>()));
    gh.factory<_i486.DeleteCategory>(
        () => _i486.DeleteCategory(gh<_i479.CategoryRepository>()));
    gh.factory<_i649.GetCategories>(
        () => _i649.GetCategories(gh<_i479.CategoryRepository>()));
    gh.factory<_i649.GetCategoriesByType>(
        () => _i649.GetCategoriesByType(gh<_i479.CategoryRepository>()));
    gh.factory<_i649.GetCategoryById>(
        () => _i649.GetCategoryById(gh<_i479.CategoryRepository>()));
    gh.factory<_i742.UpdateCategory>(
        () => _i742.UpdateCategory(gh<_i479.CategoryRepository>()));
    gh.factory<_i523.DualCategoryInitializer>(() =>
        _i523.DualCategoryInitializer(gh<_i745.CategoryLocalDataSource>()));
    gh.lazySingleton<_i630.UserRepository>(
        () => _i504.UserRepositoryImpl(gh<_i911.UserLocalDataSource>()));
    gh.factory<_i630.DeleteTransaction>(
        () => _i630.DeleteTransaction(gh<_i706.TransactionRepository>()));
    gh.factory<_i1031.GetTransactions>(
        () => _i1031.GetTransactions(gh<_i706.TransactionRepository>()));
    gh.factory<_i1031.GetTransactionsByDateRange>(() =>
        _i1031.GetTransactionsByDateRange(gh<_i706.TransactionRepository>()));
    gh.factory<_i1031.GetTransactionsByCategory>(() =>
        _i1031.GetTransactionsByCategory(gh<_i706.TransactionRepository>()));
    gh.factory<_i1031.GetTransactionsByType>(
        () => _i1031.GetTransactionsByType(gh<_i706.TransactionRepository>()));
    gh.factory<_i925.UpdateTransaction>(
        () => _i925.UpdateTransaction(gh<_i706.TransactionRepository>()));
    gh.singleton<_i503.GetCategoryName>(
        () => _i503.GetCategoryName(gh<_i479.CategoryRepository>()));
    gh.lazySingleton<_i1026.SettingsRepository>(() =>
        _i457.SettingsRepositoryImpl(gh<_i753.SettingsLocalDataSource>()));
    gh.singleton<_i491.CategoryBloc>(() => _i491.CategoryBloc(
          gh<_i24.AddCategory>(),
          gh<_i649.GetCategories>(),
          gh<_i649.GetCategoriesByType>(),
          gh<_i742.UpdateCategory>(),
          gh<_i486.DeleteCategory>(),
        ));
    gh.factory<_i371.SettingsBloc>(
        () => _i371.SettingsBloc(gh<_i1026.SettingsRepository>()));
    gh.singleton<_i527.BalanceValidator>(
        () => _i527.BalanceValidator(gh<_i706.TransactionRepository>()));
    gh.factory<_i832.GetUser>(() => _i832.GetUser(gh<_i630.UserRepository>()));
    gh.factory<_i337.UpdateProfileImage>(
        () => _i337.UpdateProfileImage(gh<_i630.UserRepository>()));
    gh.factory<_i614.UpdateUser>(
        () => _i614.UpdateUser(gh<_i630.UserRepository>()));
    gh.factory<_i378.AddTransaction>(() => _i378.AddTransaction(
          gh<_i706.TransactionRepository>(),
          gh<_i527.BalanceValidator>(),
        ));
    gh.singleton<_i30.UserBloc>(() => _i30.UserBloc(
          gh<_i832.GetUser>(),
          gh<_i614.UpdateUser>(),
          gh<_i337.UpdateProfileImage>(),
        ));
    gh.singleton<_i499.TransactionBloc>(() => _i499.TransactionBloc(
          gh<_i378.AddTransaction>(),
          gh<_i1031.GetTransactions>(),
          gh<_i1031.GetTransactionsByDateRange>(),
          gh<_i1031.GetTransactionsByCategory>(),
          gh<_i1031.GetTransactionsByType>(),
          gh<_i925.UpdateTransaction>(),
          gh<_i630.DeleteTransaction>(),
        ));
    return this;
  }
}
