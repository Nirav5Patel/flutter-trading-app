
import 'package:flutter_bloc/flutter_bloc.dart';

import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc() : super(DashboardInitial()) {
    on<LoadDashboard>((event, emit) async {
      emit(DashboardLoading());

      try {
        // Temporary mock data.
        // We will replace this with repository/API data.
        await Future.delayed(const Duration(milliseconds: 500));

        emit(
          const DashboardLoaded(
            balance: 125000,
            profitLoss: 8500,
            profitPercentage: 7.28,
          ),
        );
      } catch (e) {
        emit(DashboardError(e.toString()));
      }
    });
  }
}