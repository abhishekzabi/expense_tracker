import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../bloc/onboarding/onboarding_bloc.dart';
import '../../../bloc/onboarding/onboarding_event.dart';
import '../../../bloc/onboarding/onboarding_state.dart';
import '../../widgets/onboarding_page.dart';
import '../auth/phone_input_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<OnboardingBloc, OnboardingState>(
      listener: (context, state) {
        final currentPage = (state as OnboardingInitial).currentPage;
        if (currentPage >= 3) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const PhoneInputScreen()),
          );
        } else {
          _pageController.animateToPage(
            currentPage,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      },
      child: BlocBuilder<OnboardingBloc, OnboardingState>(
        builder: (context, state) {
          final currentPage = (state as OnboardingInitial).currentPage;

          return Scaffold(
            body: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                if (index > currentPage) {
                  context.read<OnboardingBloc>().add(OnboardingNextPage());
                } else if (index < currentPage) {
                  context.read<OnboardingBloc>().add(OnboardingPreviousPage());
                }
              },
              children: [
                OnboardingPage(
                  title: 'Privacy by Default, With Zero Ads or Hidden Tracking',
                  description: 'No ads. No trackers. No third-party analytics.',
                  currentIndex: 0,
                  totalPages: 3,
                  showSkip: true,
                  onNext: () {
                    context.read<OnboardingBloc>().add(OnboardingNextPage());
                  },
                  onSkip: () {
                    context.read<OnboardingBloc>().add(OnboardingCompleted());
                  },
                ),
                OnboardingPage(
                  title: 'Insights That Help You Spend Better Without Complexity',
                  description: 'See category-wise spending, recent activity.',
                  currentIndex: 1,
                  totalPages: 3,
                  showSkip: true,
                  onNext: () {
                    context.read<OnboardingBloc>().add(OnboardingNextPage());
                  },
                  onPrevious: () {
                    context.read<OnboardingBloc>().add(OnboardingPreviousPage());
                  },
                  onSkip: () {
                    context.read<OnboardingBloc>().add(OnboardingCompleted());
                  },
                ),
                OnboardingPage(
                  title: 'Local-First Tracking That Stays Fully On Your Device',
                  description: 'Your finances stay on your phone.',
                  currentIndex: 2,
                  totalPages: 3,
                  showSkip: false,
                  onPrevious: () {
                    context.read<OnboardingBloc>().add(OnboardingPreviousPage());
                  },
                  onGetStarted: () {
                    context.read<OnboardingBloc>().add(OnboardingCompleted());
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
