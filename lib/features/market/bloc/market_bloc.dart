
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/mock_market_feed.dart';
import 'market_event.dart';
import 'market_state.dart';

class MarketBloc extends Bloc<MarketEvent, MarketState> {
  final MockMarketFeed feed;

  StreamSubscription? _subscription;

  MarketBloc(this.feed) : super(MarketInitial()) {
    on<MarketStarted>(_onStarted);
    on<MarketQuotesReceived>(_onQuotesReceived);
  }

  void _onStarted(
      MarketStarted event,
      Emitter<MarketState> emit,
      ) {
    if (_subscription != null) return;

    emit(MarketLoading());

    _subscription = feed.quotes.listen(
          (quotes) {
        if (!isClosed) {
          add(MarketQuotesReceived(quotes));
        }
      },
      onError: (error) {
        if (!isClosed) {
          addError(error);
        }
      },
    );

    feed.start();
  }

  void _onQuotesReceived(
      MarketQuotesReceived event,
      Emitter<MarketState> emit,
      ) {
    emit(MarketLoaded(event.quotes));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await feed.dispose();
    return super.close();
  }
}
