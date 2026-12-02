
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../market/bloc/market_bloc.dart';
import '../../market/bloc/market_state.dart';
import '../bloc/trade_bloc.dart';
import '../bloc/trade_event.dart';
import '../bloc/trade_state.dart';
import '../model/trade_order.dart';

class TradingPage extends StatefulWidget {
  const TradingPage({super.key});

  @override
  State<TradingPage> createState() => _TradingPageState();
}

class _TradingPageState extends State<TradingPage> {
  final TextEditingController quantityController =
  TextEditingController(text: '1');

  TradeSide selectedSide = TradeSide.buy;

  int get quantity =>
      int.tryParse(quantityController.text.trim()) ?? 0;

  String formatPrice(int paise) {
    return '₹${(paise / 100).toStringAsFixed(2)}';
  }

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  void submitOrder(String symbol, int pricePaise) {
    if (quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid quantity'),
        ),
      );
      return;
    }

    context.read<TradeBloc>().add(
      SubmitTradeOrder(
        symbol: symbol,
        side: selectedSide,
        quantity: quantity,
        pricePaise: pricePaise,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final symbol =
        ModalRoute.of(context)?.settings.arguments as String? ??
            'RELIANCE';

    return BlocListener<TradeBloc, TradeState>(
      listener: (context, state) {
        if (state is TradeSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green.shade700,
              content: Text(
                '${state.order.side.name.toUpperCase()} order '
                    'executed successfully!',
              ),
            ),
          );
        }

        if (state is TradeFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.red.shade700,
              content: Text(state.message),
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Place Order'),
        ),
        body: BlocBuilder<MarketBloc, MarketState>(
          builder: (context, marketState) {
            if (marketState is! MarketLoaded) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final matchingStocks = marketState.quotes
                .where((stock) => stock.symbol == symbol);

            if (matchingStocks.isEmpty) {
              return const Center(
                child: Text('Stock not found'),
              );
            }

            final stock = matchingStocks.first;
            final price = stock.pricePaise;

            return BlocBuilder<TradeBloc, TradeState>(
              builder: (context, tradeState) {
                final portfolio = switch (tradeState) {
                  TradeLoaded(:final portfolio) => portfolio,
                  TradeSuccess(:final portfolio) => portfolio,
                  TradeFailure(:final portfolio) => portfolio,
                  _ => null,
                };

                if (tradeState is TradeLoading ||
                    portfolio == null) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final orderValue = quantity * price;
                final isSubmitting =
                tradeState is TradeSubmitting;

                final owned = portfolio.quantityOf(symbol);

                final buyValid =
                    selectedSide != TradeSide.buy ||
                        orderValue <= portfolio.cashBalancePaise;

                final sellValid =
                    selectedSide != TradeSide.sell ||
                        quantity <= owned;

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Text(
                      stock.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      stock.symbol,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 20),

                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Current Market Price',
                              style: TextStyle(color: Colors.grey),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              formatPrice(price),
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              'Simulated market price',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    const Text(
                      'Order Type',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Expanded(
                          child: _sideButton(
                            'BUY',
                            TradeSide.buy,
                            Colors.green,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _sideButton(
                            'SELL',
                            TradeSide.sell,
                            Colors.red,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    const Text(
                      'Quantity',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),

                    TextField(
                      controller: quantityController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Enter quantity',
                        border: OutlineInputBorder(),
                        suffixText: 'Shares',
                      ),
                    ),

                    const SizedBox(height: 20),

                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _summaryRow(
                              'Available Balance',
                              formatPrice(
                                portfolio.cashBalancePaise,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _summaryRow(
                              'Owned Shares',
                              '$owned',
                            ),
                            const Divider(height: 25),
                            _summaryRow(
                              'Estimated Order Value',
                              formatPrice(orderValue),
                              bold: true,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    if (!buyValid)
                      const Text(
                        'Insufficient available balance.',
                        style: TextStyle(color: Colors.redAccent),
                      ),

                    if (!sellValid)
                      const Text(
                        'You do not own enough shares to sell.',
                        style: TextStyle(color: Colors.redAccent),
                      ),

                    const SizedBox(height: 15),

                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                          selectedSide == TradeSide.buy
                              ? Colors.green
                              : Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: isSubmitting ||
                            quantity <= 0 ||
                            !buyValid ||
                            !sellValid
                            ? null
                            : () => submitOrder(symbol, price),
                        child: isSubmitting
                            ? const CircularProgressIndicator()
                            : Text(
                          '${selectedSide.name.toUpperCase()} '
                              '$quantity ${quantity == 1 ? 'SHARE' : 'SHARES'}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'Market orders execute immediately at the '
                          'latest available simulated market price. '
                          'No brokerage or taxes are included.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 11,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _sideButton(
      String title,
      TradeSide side,
      Color color,
      ) {
    final selected = selectedSide == side;

    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor:
        selected ? color.withValues(alpha: 0.15) : null,
        foregroundColor: color,
        side: BorderSide(
          color: selected ? color : Colors.grey,
          width: selected ? 2 : 1,
        ),
        padding: const EdgeInsets.symmetric(vertical: 15),
      ),
      onPressed: () {
        setState(() {
          selectedSide = side;
        });
      },
      child: Text(title),
    );
  }

  Widget _summaryRow(
      String label,
      String value, {
        bool bold = false,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: bold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
