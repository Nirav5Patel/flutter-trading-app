# Flutter Trading App

A mobile trading application built with **Flutter and Dart**, featuring stock watchlists, market tracking, buy/sell orders, portfolio management, and order history.

The application uses **BLoC for state management** and local storage to maintain trading and watchlist data.

## Features

### 1. Dashboard
- Overview of account balance and portfolio information.
- Quick access to important trading sections.
- Summary of trading activity.

### 2. Market & Watchlists
- Browse available stocks with simulated market prices.
- Create and manage multiple watchlists.
- Add and remove stocks from watchlists.
- Reorder stocks within a watchlist.
- Persist watchlists locally.

### 3. Buy & Sell Orders
- Place market buy and sell orders.
- Validate order quantity and available balance.
- Prevent duplicate order submissions.
- Update cash balance and holdings after successful trades.
- Maintain weighted average purchase price.

### 4. Portfolio & Holdings
- View owned stocks and quantities.
- Track average purchase price and current market value.
- Calculate unrealized profit and loss.
- Track realized profit and loss from completed sell orders.

### 5. Order History
- View previous buy and sell orders.
- Display order details, quantities, prices, and execution times.
- Review trading activity in chronological order.

## Tech Stack

| Technology | Usage |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Programming language |
| BLoC | State management |
| SharedPreferences | Local data persistence |
| Material Design | Application UI |

## Project Architecture

The project follows a feature-based folder structure.

```text
lib/
├── core/
│   ├── navigation/
│   ├── theme/
│   └── utilities.dart
│
├── data/
│
├── features/
│   ├── dashboard/
│   │   ├── bloc/
│   │   └── pages/
│   │
│   ├── market/
│   │   ├── bloc/
│   │   ├── data/
│   │   ├── models/
│   │   └── pages/
│   │
│   ├── portfolio/
│   │   ├── bloc/
│   │   ├── pages/
│   │   └── widgets/
│   │
│   ├── trading/
│   │   ├── bloc/
│   │   ├── data/
│   │   ├── model/
│   │   └── pages/
│   │
│   └── watchlist/
│       ├── bloc/
│       ├── data/
│       ├── models/
│       └── pages/
│
└── main.dart
```

## Getting Started

### Prerequisites

- Flutter SDK (stable channel)
- Dart SDK
- Android Studio or Visual Studio Code
- Android emulator or physical device

### Installation

1. Clone the repository:

```bash
git clone https://github.com/Nirav5Patel/flutter-trading-app.git
```

2. Navigate to the project directory:

```bash
cd flutter-trading-app
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

## State Management

The application uses the BLoC pattern to separate business logic from the UI.

Different features have dedicated BLoC components for managing application state, processing user actions, and updating the interface.

## Data & Market Simulation

- Market prices are simulated using mock market data.
- Trading orders and portfolio information are stored locally.
- Watchlist information is persisted using SharedPreferences.
- This project does not connect to a live stock exchange or execute real financial transactions.

## Future Improvements

- Integration with live stock market APIs.
- Backend integration for user accounts and trading data.
- Real-time market price updates.
- Authentication and user-specific portfolios.
- Advanced charts and market analytics.

## Author

**Nirav Patel**

GitHub: [Nirav5Patel](https://github.com/Nirav5Patel)

## Repository

[Flutter Trading App – GitHub](https://github.com/Nirav5Patel/flutter-trading-app)

## Video Link

https://drive.google.com/file/d/1z07NRpqlcSBC9P6sqPFRhUpuVr4gMVyl/view?usp=sharing