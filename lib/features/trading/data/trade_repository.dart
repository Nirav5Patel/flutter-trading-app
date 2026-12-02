
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/portfolio_snapshot.dart';
import '../model/trade_order.dart';

class TradeRepository {
  static const String _storageKey = 'trading_portfolio';

  static const int initialCashPaise = 10000000; // ₹1,00,000

  Future<PortfolioSnapshot> loadPortfolio() async {
    final prefs = await SharedPreferences.getInstance();
    final savedData = prefs.getString(_storageKey);

    if (savedData == null) {
      return const PortfolioSnapshot(
        cashBalancePaise: initialCashPaise,
        holdings: {},
        orders: [],
      );
    }

    return PortfolioSnapshot.fromJson(
      jsonDecode(savedData) as Map<String, dynamic>,
    );
  }

  Future<void> _save(PortfolioSnapshot portfolio) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _storageKey,
      jsonEncode(portfolio.toJson()),
    );
  }

  Future<PortfolioSnapshot> executeOrder({
    required String symbol,
    required TradeSide side,
    required int quantity,
    required int pricePaise,
  }) async {
    if (quantity <= 0) {
      throw Exception('Quantity must be greater than zero.');
    }

    if (pricePaise <= 0) {
      throw Exception('Invalid stock price.');
    }

    if (quantity > 100000) {
      throw Exception('Maximum order quantity is 100000.');
    }
    
    final portfolio = await loadPortfolio();

    final existingPosition = portfolio.holdings[symbol];
    final oldQuantity = existingPosition?.quantity ?? 0;
    final oldAverageCost = existingPosition?.averageCostPaise ?? 0;
    const maxSafeInteger = 9007199254740991;

    if (quantity > 0 &&
        pricePaise > 0 &&
        quantity > maxSafeInteger ~/ pricePaise) {
      throw Exception('Order value is too large.');
    }

    final totalPaise = quantity * pricePaise;

    if (totalPaise <= 0) {
      throw Exception('Invalid order value.');
    }
    
    final updatedHoldings =
    Map<String, HoldingPosition>.from(portfolio.holdings);

    var updatedCash = portfolio.cashBalancePaise;
    var updatedRealizedPnl = portfolio.realizedPnlPaise;

    if (side == TradeSide.buy) {
      if (updatedCash < totalPaise) {
        throw Exception('Insufficient balance.');
      }

      updatedCash -= totalPaise;

      final newQuantity = oldQuantity + quantity;

      // Weighted average purchase price.
      final newAverageCost = oldQuantity == 0
          ? pricePaise
          : ((oldQuantity * oldAverageCost) + totalPaise) ~/
          newQuantity;

      updatedHoldings[symbol] = HoldingPosition(
        quantity: newQuantity,
        averageCostPaise: newAverageCost,
      );
    } else {
      if (oldQuantity < quantity) {
        throw Exception('Insufficient shares to sell.');
      }

      updatedCash += totalPaise;

      // Realized P&L uses the average cost of the sold shares.
      updatedRealizedPnl +=
          (pricePaise - oldAverageCost) * quantity;

      final remainingQuantity = oldQuantity - quantity;

      if (remainingQuantity == 0) {
        updatedHoldings.remove(symbol);
      } else {
        updatedHoldings[symbol] = HoldingPosition(
          quantity: remainingQuantity,
          averageCostPaise: oldAverageCost,
        );
      }
    }

    final order = TradeOrder(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      symbol: symbol,
      side: side,
      quantity: quantity,
      pricePaise: pricePaise,
      totalPaise: totalPaise,
      executedAt: DateTime.now(),
    );

    final updatedPortfolio = PortfolioSnapshot(
      cashBalancePaise: updatedCash,
      holdings: updatedHoldings,
      orders: [...portfolio.orders, order],
      realizedPnlPaise: updatedRealizedPnl,
    );

    await _save(updatedPortfolio);

    return updatedPortfolio;
  }
}
