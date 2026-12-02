
import 'package:equatable/equatable.dart';

import '../model/portfolio_snapshot.dart';
import '../model/trade_order.dart';

abstract class TradeState extends Equatable {
  const TradeState();

  @override
  List<Object?> get props => [];
}

class TradeInitial extends TradeState {}

class TradeLoading extends TradeState {}

class TradeLoaded extends TradeState {
  final PortfolioSnapshot portfolio;

  const TradeLoaded(this.portfolio);

  @override
  List<Object?> get props => [portfolio];
}

class TradeSubmitting extends TradeState {}

class TradeSuccess extends TradeState {
  final PortfolioSnapshot portfolio;
  final TradeOrder order;

  const TradeSuccess({
    required this.portfolio,
    required this.order,
  });

  @override
  List<Object?> get props => [portfolio, order];
}

class TradeFailure extends TradeState {
  final String message;
  final PortfolioSnapshot? portfolio;

  const TradeFailure({
    required this.message,
    this.portfolio,
  });

  @override
  List<Object?> get props => [message, portfolio];
}
