
import 'dart:async';
import 'dart:math';

import '../models/stock_quote.dart';

class MockMarketFeed {
  MockMarketFeed({
    this.tickInterval = const Duration(milliseconds: 20),
    int? seed,
  }) : _random = Random(seed) {
    final now = DateTime.now();

    _quotes = [
      _stock('RELIANCE', 'Reliance Industries', 125000, now),
      _stock('TCS', 'Tata Consultancy Services', 350000, now),
      _stock('INFY', 'Infosys', 185000, now),
      _stock('HDFCBANK', 'HDFC Bank', 168000, now),
      _stock('ICICIBANK', 'ICICI Bank', 132000, now),
      _stock('SBIN', 'State Bank of India', 82000, now),
      _stock('ITC', 'ITC Limited', 45000, now),
      _stock('LT', 'Larsen & Toubro', 365000, now),
      _stock('BHARTIARTL', 'Bharti Airtel', 195000, now),
      _stock('AXISBANK', 'Axis Bank', 115000, now),
    ];
  }

  final Duration tickInterval;
  final Random _random;

  final StreamController<List<StockQuote>> _controller =
  StreamController<List<StockQuote>>.broadcast();

  late List<StockQuote> _quotes;
  Timer? _timer;

  Stream<List<StockQuote>> get quotes => _controller.stream;

  List<StockQuote> get currentQuotes =>
      List.unmodifiable(_quotes);

  bool get isRunning => _timer?.isActive ?? false;

  StockQuote _stock(
      String symbol,
      String name,
      int price,
      DateTime now,
      ) {
    return StockQuote(
      symbol: symbol,
      name: name,
      pricePaise: price,
      previousClosePaise: price,
      updatedAt: now,
    );
  }

  void start() {
    if (isRunning) return;

    _controller.add(currentQuotes);

    _timer = Timer.periodic(tickInterval, (_) {
      _applyTick();
      _controller.add(currentQuotes);
    });
  }

  void _applyTick() {
    final index = _random.nextInt(_quotes.length);
    final stock = _quotes[index];

    // Simulate a small movement between -20 and +20 paise.
    final movement = _random.nextInt(41) - 20;

    final newPrice = max(
      1,
      stock.pricePaise + movement,
    );

    _quotes[index] = stock.copyWith(
      pricePaise: newPrice,
      updatedAt: DateTime.now(),
    );
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> dispose() async {
    stop();
    await _controller.close();
  }
}
