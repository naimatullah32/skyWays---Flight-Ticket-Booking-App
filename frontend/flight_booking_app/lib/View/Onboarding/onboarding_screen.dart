import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../Bloc/OnboardingBloc/onboarding_bloc.dart';
import '../../Bloc/OnboardingBloc/onboarding_event.dart';
import '../../Bloc/OnboardingBloc/onboarding_state.dart';
import '../../Config/AppColors/app_colors.dart';
import '../../Config/AppConstants/app_constants.dart';
import '../../Config/AppRoutes/routes_name.dart';
import '../../Models/onboarding_model.dart';
import '../../Services/Storage/storage_service.dart';
import '../../Utils/Extensions/context_extension.dart';
import '../../Utils/Helpers/service_locator.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => OnboardingBloc(storage: getIt<StorageService>()),
      child: const _OnboardingView(),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  // PageController sirf UI ka tool hai — state Bloc ke paas hi hai
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = OnboardingModel.pages;

    return Scaffold(
      body: MultiBlocListener(
        listeners: [
          // Bloc ka index badle → PageView ko sync karo
          BlocListener<OnboardingBloc, OnboardingState>(
            listenWhen: (p, c) => p.currentIndex != c.currentIndex,
            listener: (context, state) {
              if (_pageController.hasClients &&
                  _pageController.page?.round() != state.currentIndex) {
                _pageController.animateToPage(
                  state.currentIndex,
                  duration: AppConstants.shortAnim,
                  curve: Curves.easeOutCubic,
                );
              }
            },
          ),
          // Finish → Login
          BlocListener<OnboardingBloc, OnboardingState>(
            listenWhen: (p, c) => !p.isFinished && c.isFinished,
            listener: (context, _) => Navigator.pushNamedAndRemoveUntil(
              context,
              RoutesName.login,
                  (_) => false,
            ),
          ),
        ],
        child: SafeArea(
          child: Column(
            children: [
              // ---------- Skip ----------
              Align(
                alignment: Alignment.centerRight,
                child: BlocBuilder<OnboardingBloc, OnboardingState>(
                  buildWhen: (p, c) => p.isLastPage != c.isLastPage,
                  builder: (context, state) {
                    return AnimatedOpacity(
                      opacity: state.isLastPage ? 0 : 1,
                      duration: AppConstants.shortAnim,
                      child: TextButton(
                        onPressed: state.isLastPage
                            ? null
                            : () => context
                            .read<OnboardingBloc>()
                            .add(const OnboardingCompleted()),
                        child: const Text('Skip'),
                      ),
                    );
                  },
                ),
              ),

              // ---------- Pages ----------
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: pages.length,
                  onPageChanged: (index) => context
                      .read<OnboardingBloc>()
                      .add(OnboardingPageChanged(index)),
                  itemBuilder: (_, index) => _OnboardingPage(data: pages[index]),
                ),
              ),

              // ---------- Indicator + Buttons ----------
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spaceLg,
                  AppConstants.spaceMd,
                  AppConstants.spaceLg,
                  AppConstants.spaceLg,
                ),
                child: BlocBuilder<OnboardingBloc, OnboardingState>(
                  builder: (context, state) {
                    return Column(
                      children: [
                        SmoothPageIndicator(
                          controller: _pageController,
                          count: state.totalPages,
                          effect: ExpandingDotsEffect(
                            dotHeight: 8,
                            dotWidth: 8,
                            expansionFactor: 3.5,
                            spacing: 6,
                            activeDotColor: AppColors.accent,
                            dotColor: context.borderColor,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceLg),
                        ElevatedButton(
                          onPressed: () => context
                              .read<OnboardingBloc>()
                              .add(const OnboardingNextPressed()),
                          child: AnimatedSwitcher(
                            duration: AppConstants.shortAnim,
                            child: Text(
                              state.isLastPage ? 'Get Started' : 'Next',
                              key: ValueKey(state.isLastPage),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final OnboardingModel data;
  const _OnboardingPage({required this.data});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spaceLg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Illustration placeholder — asli image aane par isko replace karein
          Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary.withValues(alpha: 0.12),
                  AppColors.accent.withValues(alpha: 0.14),
                ],
              ),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Icon(
                data.icon,
                size: 92,
                color: context.isDark ? AppColors.accent : AppColors.primary,
              ),
            ),
          ),

          const SizedBox(height: AppConstants.spaceXl),

          Text(
            data.title,
            textAlign: TextAlign.center,
            style: context.text.headlineMedium,
          ),

          const SizedBox(height: AppConstants.spaceMd),

          Text(
            data.description,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium?.copyWith(height: 1.6),
          ),
        ],
      ),
    );
  }
}