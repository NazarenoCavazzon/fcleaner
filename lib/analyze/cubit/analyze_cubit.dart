import 'package:bloc/bloc.dart';
import 'package:cleaner_repository/cleaner_repository.dart';
import 'package:equatable/equatable.dart';

part 'analyze_state.dart';

class AnalyzeCubit extends Cubit<AnalyzeState> {
  AnalyzeCubit(this._cleanerRepository) : super(const AnalyzeState());

  final CleanerRepository _cleanerRepository;

  Future<void> analyze() async {
    emit(state.copyWith(status: AnalyzeStatus.analyzing));

    try {
      final analysis = await _cleanerRepository.analyze();

      emit(
        state.copyWith(
          status: AnalyzeStatus.analyzed,
          cleanUpAnalysis: analysis,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: AnalyzeStatus.error));
    }
  }
}
