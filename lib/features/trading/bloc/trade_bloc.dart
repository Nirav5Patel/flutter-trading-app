
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/trade_repository.dart';
import 'trade_event.dart';
import 'trade_state.dart';

class TradeBloc extends Bloc<TradeEvent, TradeState> {
  final TradeRepository repository;

  TradeBloc(this.repository) : super(TradeInitial()) {
    on<TradeStarted>(_onStarted);
    on<SubmitTradeOrder>(_onSubmit);
  }

  Future<void> _onStarted(
      TradeStarted event,
      Emitter<TradeState> emit,
      ) async {
    emit(TradeLoading());

    try {
      final portfolio = await repository.loadPortfolio();
      emit(TradeLoaded(portfolio));
    } catch (e) {
      emit(TradeFailure(message: e.toString()));
    }
  }

  Future<void> _onSubmit(
      SubmitTradeOrder event,
      Emitter<TradeState> emit,
      ) async {
    final previous = state;
    if (state is TradeSubmitting) return;
    final currentPortfolio = switch (previous) {
      TradeLoaded(:final portfolio) => portfolio,
      TradeSuccess(:final portfolio) => portfolio,
      TradeFailure(:final portfolio) => portfolio,
      _ => null,
    };

    if (currentPortfolio == null) return;

    emit(TradeSubmitting());

    try {
      final updated = await repository.executeOrder(
        symbol: event.symbol,
        side: event.side,
        quantity: event.quantity,
        pricePaise: event.pricePaise,
      );

      emit(
        TradeSuccess(
          portfolio: updated,
          order: updated.orders.last,
        ),
      );
    } catch (e) {
      emit(
        TradeFailure(
          message: e.toString().replaceFirst('Exception: ', ''),
          portfolio: currentPortfolio,
        ),
      );
    }
  }
}
