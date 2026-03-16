import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';
import 'onboarding_event.dart';
import 'onboarding_state.dart';

class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  OnboardingBloc() : super(const OnboardingInitial()) {
    on<OnboardingNextPage>(_onNextPage);
    on<OnboardingPreviousPage>(_onPreviousPage);
    on<OnboardingCompleted>(_onCompleted);
  }

  void _onNextPage(OnboardingNextPage event, Emitter<OnboardingState> emit) {
    final currentPage = (state as OnboardingInitial).currentPage;
    if (currentPage < 2) {
      emit(OnboardingInitial(currentPage: currentPage + 1));
    }
  }

  void _onPreviousPage(
      OnboardingPreviousPage event, Emitter<OnboardingState> emit) {
    final currentPage = (state as OnboardingInitial).currentPage;
    if (currentPage > 0) {
      emit(OnboardingInitial(currentPage: currentPage - 1));
    }
  }

  Future<void> _onCompleted(
      OnboardingCompleted event, Emitter<OnboardingState> emit) async {
    // Save onboarding completion status
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyOnboardingCompleted, true);
    emit(const OnboardingInitial(currentPage: 3));
  }
}

