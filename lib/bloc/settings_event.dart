import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object> get props => [];
}

class LoadSettings extends SettingsEvent {}

class ToggleTheme extends SettingsEvent {}

class UpdateUserName extends SettingsEvent {
  final String userName;

  const UpdateUserName(this.userName);

  @override
  List<Object> get props => [userName];
}
