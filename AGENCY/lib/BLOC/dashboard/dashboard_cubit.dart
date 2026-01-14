import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repos/dashboard/dashboard_repository.dart';
import '../../data/repos/dashboard/dashboard_repository_impl.dart';
import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final DashboardRepository repository;

  DashboardCubit({required this.repository}) : super(DashboardInitial());

  Future<void> fetchStats() async {
    emit(DashboardLoading());
    try {
      final stats = await repository.getDashboardStats();
      emit(DashboardLoaded(stats));
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }
}
