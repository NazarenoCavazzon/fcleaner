import 'package:bloc/bloc.dart';
import 'package:cleaner_repository/cleaner_repository.dart';
import 'package:equatable/equatable.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required AnalysisResult cleanUpAnalysis,
    required CleanerRepository cleanerRepository,
  })  : _cleanerRepository = cleanerRepository,
        super(
          HomeState(
            cleanUpAnalysis: cleanUpAnalysis,
          ),
        );

  void selectTab(HomeTab? tab) {
    emit(state.copyWith(selectedTab: tab));
  }

  void selectCategory(String categoryId) {
    emit(
      state.copyWith(
        selectedCategories: {
          ...state.selectedCategories,
          categoryId: !(state.selectedCategories[categoryId] ?? false),
        },
      ),
    );
  }

  void unselectCategory(String categoryId) {
    emit(
      state.copyWith(
        selectedCategories: {
          ...state.selectedCategories,
          categoryId: false,
        },
      ),
    );
  }

  void cleanUp() {
    final categories = state.cleanUpAnalysis.categories
        .where((category) => state.selectedCategories[category.id] ?? false)
        .toList();

    final result = _cleanerRepository.clean(
      analysis: state.cleanUpAnalysis,
      categoryIds: categories.map((category) => category.id).toList(),
    );

    final newCleanUpAnalysis = state.cleanUpAnalysis.copyWith(
      categories: state.cleanUpAnalysis.categories
          .where(
            (category) => !categories
                .map((category) => category.id)
                .contains(category.id),
          )
          .toList(),
    );

    emit(
      state.copyWith(
        cleanUpResult: result,
        cleanUpAnalysis: newCleanUpAnalysis,
        selectedCategories: const {},
      ),
    );
  }

  final CleanerRepository _cleanerRepository;
}
