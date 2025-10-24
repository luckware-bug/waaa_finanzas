import 'package:equatable/equatable.dart';
import '../../domain/entities/financial_settings.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {}

class SettingsLoading extends SettingsState {}

class SettingsLoaded extends SettingsState {
  final FinancialSettings settings;

  const SettingsLoaded(this.settings);

  @override
  List<Object?> get props => [settings];
}

class SettingsError extends SettingsState {
  final String message;

  const SettingsError(this.message);

  @override
  List<Object?> get props => [message];
}

class SettingsUpdating extends SettingsState {
  final FinancialSettings currentSettings;

  const SettingsUpdating(this.currentSettings);

  @override
  List<Object?> get props => [currentSettings];
}

class SettingsUpdated extends SettingsState {
  final FinancialSettings settings;
  final String message;

  const SettingsUpdated(this.settings, [this.message = 'Configuración actualizada']);

  @override
  List<Object?> get props => [settings, message];
}

