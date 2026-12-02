
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../market/bloc/market_bloc.dart';
import '../../market/bloc/market_state.dart';
import '../../trading/bloc/trade_bloc.dart';
import '../../trading/bloc/trade_state.dart';
import '../../trading/model/portfolio_snapshot.dart';
import '../../trading/bloc/trade_event.dart';

enum HoldingsSort {
  investedValue,
  profitLoss,
}

class HoldingsPage extends StatefulWidget {
  const HoldingsPage({super.key});

  @override
  State<HoldingsPage> createState() => _HoldingsPageState();
}

class _HoldingsPageState extends State<HoldingsPage> {
  HoldingsSort sortBy = HoldingsSort.investedValue;

  String formatMoney(num paise) {
    final rupees = paise / 100;
    return '₹${rupees.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Holdings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: 'Order History',
            onPressed: () {
              Navigator.pushNamed(context, '/orders');
            },
          ),
        ],
      ),
      body: BlocBuilder<TradeBloc, TradeState>(
        builder: (context, tradeState) {
          if (tradeState is TradeInitial ||
              tradeState is TradeLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          PortfolioSnapshot? portfolio;

          if (tradeState is TradeLoaded) {
            portfolio = tradeState.portfolio;
          } else if (tradeState is TradeSuccess) {
            portfolio = tradeState.portfolio;
          } else if (tradeState is TradeFailure) {
            portfolio = tradeState.portfolio;
          } else if (tradeState is TradeSubmitting) {
            // Preserve the screen while an order is processing.
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (portfolio == null) {
            return const Center(
              child: Text('Unable to load portfolio.'),
            );
          }

          return BlocBuilder<MarketBloc, MarketState>(
            builder: (context, marketState) {
              final quotes = marketState is MarketLoaded
                  ? marketState.quotes
                  : [];

              final positions = portfolio!.holdings.entries
                  .where((entry) => entry.value.quantity > 0)
                  .toList();

              num  investedValue = 0;
              num currentValue = 0;

              for (final entry in positions) {
                final position = entry.value;
                final quote = quotes
                    .where((item) => item.symbol == entry.key)
                    .firstOrNull;

                final currentPrice =
                    quote?.pricePaise ??
                        position.averageCostPaise;

                investedValue +=
                    position.quantity * position.averageCostPaise;

                currentValue +=
                    position.quantity * currentPrice;
              }

              final unrealizedPnl =
                  currentValue - investedValue;

              positions.sort((a, b) {
                if (sortBy == HoldingsSort.investedValue) {
                  final aValue =
                      a.value.quantity * a.value.averageCostPaise;
                  final bValue =
                      b.value.quantity * b.value.averageCostPaise;

                  return bValue.compareTo(aValue);
                }

                final aQuote = quotes
                    .where((item) => item.symbol == a.key)
                    .firstOrNull;
                final bQuote = quotes
                    .where((item) => item.symbol == b.key)
                    .firstOrNull;

                final aPnl = a.value.quantity *
                    ((aQuote?.pricePaise ??
                        a.value.averageCostPaise) -
                        a.value.averageCostPaise);

                final bPnl = b.value.quantity *
                    ((bQuote?.pricePaise ??
                        b.value.averageCostPaise) -
                        b.value.averageCostPaise);

                return bPnl.compareTo(aPnl);
              });

              return RefreshIndicator(
                onRefresh: () async {
                  context.read<TradeBloc>().add(
                    const TradeStarted(),
                  );
                },
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _summaryCard(
                      investedValue: investedValue,
                      currentValue: currentValue,
                      pnl: unrealizedPnl,
                    ),
                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Your Stocks (${positions.length})',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium,
                        ),
                        DropdownButton<HoldingsSort>(
                          value: sortBy,
                          items: const [
                            DropdownMenuItem(
                              value: HoldingsSort.investedValue,
                              child: Text('Invested value'),
                            ),
                            DropdownMenuItem(
                              value: HoldingsSort.profitLoss,
                              child: Text('Profit / Loss'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                sortBy = value;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (positions.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Text(
                            'No holdings yet. Buy stocks to see them here.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),

                    ...positions.map((entry) {
                      final position = entry.value;
                      final quote = quotes
                          .where((item) => item.symbol == entry.key)
                          .firstOrNull;

                      final currentPrice =
                          quote?.pricePaise ??
                              position.averageCostPaise;

                      final stockInvested =
                          position.quantity *
                              position.averageCostPaise;

                      final stockCurrent =
                          position.quantity * currentPrice;

                      final stockPnl =
                          stockCurrent - stockInvested;

                      final pnlPercent = stockInvested == 0
                          ? 0.0
                          : stockPnl * 100 / stockInvested;

                      return Card(
                        margin:
                        const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    entry.key,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    formatMoney(stockCurrent),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _detailRow(
                                'Quantity',
                                '${position.quantity}',
                              ),
                              _detailRow(
                                'Average price',
                                formatMoney(
                                  position.averageCostPaise,
                                ),
                              ),
                              _detailRow(
                                'Current price',
                                formatMoney(currentPrice),
                              ),
                              _detailRow(
                                'Invested value',
                                formatMoney(stockInvested),
                              ),
                              const Divider(),
                              Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('P&L'),
                                  Text(
                                    '${stockPnl >= 0 ? '+' : ''}'
                                        '${formatMoney(stockPnl)} '
                                        '(${pnlPercent.toStringAsFixed(2)}%)',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: stockPnl >= 0
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _summaryCard({
    required num investedValue,
    required num currentValue,
    required num pnl,
  }) {
    final percentage = investedValue == 0
        ? 0.0
        : pnl * 100 / investedValue;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Portfolio Overview',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _detailRow(
              'Invested value',
              formatMoney(investedValue),
            ),
            _detailRow(
              'Current value',
              formatMoney(currentValue),
            ),
            const Divider(),
            const Text('Total Unrealized P&L'),
            const SizedBox(height: 6),
            Text(
              '${pnl >= 0 ? '+' : ''}${formatMoney(pnl)}',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: pnl >= 0 ? Colors.green : Colors.red,
              ),
            ),
            Text(
              '${percentage.toStringAsFixed(2)}%',
              style: TextStyle(
                color: pnl >= 0 ? Colors.green : Colors.red,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
