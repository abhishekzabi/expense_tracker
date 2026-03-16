import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

class OnboardingPage extends StatelessWidget {
  final String title;
  final String description;
  final int currentIndex;
  final int totalPages;
  final bool showSkip;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final VoidCallback? onSkip;
  final VoidCallback? onGetStarted;

  const OnboardingPage({
    super.key,
    required this.title,
    required this.description,
    required this.currentIndex,
    required this.totalPages,
    this.showSkip = true,
    this.onNext,
    this.onPrevious,
    this.onSkip,
    this.onGetStarted,
  });

  @override
  Widget build(BuildContext context) {
    final isLast = currentIndex == totalPages - 1;
    final isFirst = currentIndex == 0;

    return Stack(
      children: [
        // Background image with bokeh effect
        Positioned.fill(
          child: Image.asset(
            'assets/images/entryimage.png',
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: const Color(0xFF0A1A2E), // Dark blue/teal fallback
              );
            },
          ),
        ),
        
        // Skip button (top right, only on first 2 pages)
        if (showSkip && !isLast)
          Positioned(
            top: 50,
            right: 24,
            child: TextButton(
              onPressed: onSkip,
              child: const Text(
                'SKIP',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),

        // Bottom overlay with content
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.8),
                  Colors.black,
                ],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Page indicators (white tab-like sections above text)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    totalPages,
                    (index) => Container(
                      width: index == currentIndex ? 32 : 8,
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: index <= currentIndex
                            ? Colors.white
                            : Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(1.5),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                
                // Title
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 12),
                
                // Description
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 16,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 32),
                
                // Navigation buttons
                if (isFirst)
                  // First page: Full width Next button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: onNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.primaryBlue, // Blue
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Next',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  )
                else
                  // Other pages: Back button + Next/Get Started button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Previous button (circular with arrow)
                      GestureDetector(
                        onTap: onPrevious,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_back,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      
                      // Next/Get Started button
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: ElevatedButton(
                            onPressed: isLast ? onGetStarted : onNext,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppConstants.primaryBlue, // Blue
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: Text(
                              isLast ? 'Get Started' : 'Next',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),

        // Shield icon in center (large blue shield with padlock)
        Center(
          child: Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              color: AppConstants.primaryBlue.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Shield background
                Container(
                  width: 100,
                  height: 100,
                  decoration: const BoxDecoration(
                    color: AppConstants.primaryBlue,
                    shape: BoxShape.circle,
                  ),
                ),
                // Padlock icon
                const Icon(
                  Icons.lock,
                  size: 50,
                  color: Color(0xFF0D47A1), // Darker blue for padlock
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
