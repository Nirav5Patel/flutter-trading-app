
import 'package:equatable/equatable.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  final double balance;
  final double profitLoss;
  final double profitPercentage;

  const DashboardLoaded({
    required this.balance,
    required this.profitLoss,
    required this.profitPercentage,
  });

  @override
  List<Object?> get props => [
    balance,
    profitLoss,
    profitPercentage,
  ];
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError(this.message);

  @override
  List<Object?> get props => [message];
}