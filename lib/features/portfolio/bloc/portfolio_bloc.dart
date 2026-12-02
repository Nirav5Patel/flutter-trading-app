
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../trading/data/trade_repository.dart';
import 'portfolio_event.dart';
import 'portfolio_state.dart';

class PortfolioBloc extends Bloc<PortfolioEvent, PortfolioState> {
  final TradeRepository repository;

  PortfolioBloc({
    required this.repository,
  }) : super(PortfolioInitial()) {
    on<PortfolioLoadRequested>(_onLoadRequested);
    on<PortfolioRefreshRequested>(_onRefreshRequested);
  }

  Future<void> _onLoadRequested(
      PortfolioLoadRequested event,
      Emitter<PortfolioState> emit,
      ) async {
    await _loadPortfolio(emit);
  }

  Future<void> _onRefreshRequested(
      PortfolioRefreshRequested event,
      Emitter<PortfolioState> emit,
      ) async {
    await _loadPortfolio(emit);
  }

  Future<void> _loadPortfolio(
      Emitter<PortfolioState> emit,
      ) async {
    try {
      emit(PortfolioLoading());

      final portfolio = await repository.loadPortfolio();

      emit(PortfolioLoaded(portfolio));
    } catch (error) {
      emit(PortfolioError(error.toString()));
    }
  }
}
