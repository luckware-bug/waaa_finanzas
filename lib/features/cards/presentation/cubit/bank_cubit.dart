import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/bank.dart';
import '../../domain/repositories/bank_repository.dart';

// Events
abstract class BankEvent extends Equatable {
  const BankEvent();

  @override
  List<Object?> get props => [];
}

class LoadBanks extends BankEvent {}

class CreateBank extends BankEvent {
  final Bank bank;
  const CreateBank(this.bank);
  
  @override
  List<Object?> get props => [bank];
}

class UpdateBank extends BankEvent {
  final Bank bank;
  const UpdateBank(this.bank);
  
  @override
  List<Object?> get props => [bank];
}

class DeleteBank extends BankEvent {
  final String id;
  const DeleteBank(this.id);
  
  @override
  List<Object?> get props => [id];
}

class SearchBanks extends BankEvent {
  final String query;
  const SearchBanks(this.query);
  
  @override
  List<Object?> get props => [query];
}

// States
abstract class BankState extends Equatable {
  const BankState();

  @override
  List<Object?> get props => [];
}

class BankInitial extends BankState {}

class BankLoading extends BankState {}

class BankLoaded extends BankState {
  final List<Bank> banks;
  const BankLoaded(this.banks);
  
  @override
  List<Object?> get props => [banks];
}

class BankError extends BankState {
  final String message;
  const BankError(this.message);
  
  @override
  List<Object?> get props => [message];
}

// Cubit
class BankCubit extends Cubit<BankState> {
  final BankRepository _bankRepository;

  BankCubit(this._bankRepository) : super(BankInitial());

  Future<void> loadBanks() async {
    emit(BankLoading());
    try {
      final banks = await _bankRepository.getAllBanks();
      emit(BankLoaded(banks));
    } catch (e) {
      emit(BankError('Error al cargar bancos: ${e.toString()}'));
    }
  }

  Future<void> createBank(Bank bank) async {
    try {
      await _bankRepository.createBank(bank);
      await loadBanks();
    } catch (e) {
      emit(BankError('Error al crear banco: ${e.toString()}'));
    }
  }

  Future<void> updateBank(Bank bank) async {
    try {
      await _bankRepository.updateBank(bank);
      await loadBanks();
    } catch (e) {
      emit(BankError('Error al actualizar banco: ${e.toString()}'));
    }
  }

  Future<void> deleteBank(String id) async {
    try {
      await _bankRepository.deleteBank(id);
      await loadBanks();
    } catch (e) {
      emit(BankError('Error al eliminar banco: ${e.toString()}'));
    }
  }

  Future<void> searchBanks(String query) async {
    try {
      final banks = await _bankRepository.searchBanks(query);
      emit(BankLoaded(banks));
    } catch (e) {
      emit(BankError('Error al buscar bancos: ${e.toString()}'));
    }
  }
}
