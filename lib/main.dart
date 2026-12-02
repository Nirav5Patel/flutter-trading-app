
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/navigation/main_navigation_page.dart';
import 'core/theme/app_theme.dart';

import 'features/market/bloc/market_bloc.dart';
import 'features/market/bloc/market_event.dart';
import 'features/market/data/mock_market_feed.dart';
import 'features/market/pages/market_page.dart';

import 'features/portfolio/pages/holding_page.dart';
import 'features/trading/pages/order_history_page.dart';
import 'features/watchlist/bloc/watchlist_bloc.dart';
import 'features/watchlist/bloc/watchlist_event.dart';
import 'features/watchlist/data/watchlist_repository.dart';
import 'features/watchlist/pages/watching_page.dart';

import 'features/trading/bloc/trade_bloc.dart';
import 'features/trading/bloc/trade_event.dart';
import 'features/trading/data/trade_repository.dart';
import 'features/trading/pages/trading_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TradingApp());
}

class TradingApp extends StatelessWidget {
  const TradingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<MockMarketFeed>(
          create: (_) => MockMarketFeed(
            tickInterval: const Duration(milliseconds: 20),
          ),
        ),
        RepositoryProvider<WatchlistRepository>(
          create: (_) => WatchlistRepository(),
        ),
        RepositoryProvider<TradeRepository>(
          create: (_) => TradeRepository(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<MarketBloc>(
            lazy: false,
            create: (context) => MarketBloc(
              context.read<MockMarketFeed>(),
            )..add(const MarketStarted()),
          ),
          BlocProvider<WatchlistBloc>(
            lazy: false,
            create: (context) => WatchlistBloc(
              feed: context.read<MockMarketFeed>(),
              repository: context.read<WatchlistRepository>(),
            )..add(const WatchlistsStarted()),
          ),
          BlocProvider<TradeBloc>(
            lazy: false,
            create: (context) => TradeBloc(
              context.read<TradeRepository>(),
            )..add(const TradeStarted()),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Trading App',
          theme: AppTheme.darkTheme,
          home: const MainNavigationPage(),
          routes: {
            '/market': (_) => const MarketPage(),
            '/trading': (_) => const TradingPage(),
            '/holdings': (context) => const HoldingsPage(),
            '/orders': (context) => const OrderHistoryPage(),
          },
        ),
      ),
    );
  }
}
