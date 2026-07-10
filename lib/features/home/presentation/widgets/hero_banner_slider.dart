import 'dart:async';

import 'package:apk_marketplace_tidiart/core/constants.dart';
import 'package:apk_marketplace_tidiart/shared/widgets/luxury_card.dart';
import 'package:flutter/material.dart';

class HeroBannerSlider extends StatefulWidget {
  const HeroBannerSlider({super.key});

  @override
  State<HeroBannerSlider> createState() => _HeroBannerSliderState();
}

class _HeroBannerSliderState extends State<HeroBannerSlider> {
  final PageController _controller = PageController(viewportFraction: 0.92);
  Timer? _timer;
  int _currentIndex = 0;

  static const _banners = [
    (
      title: 'Koleksi Heritage Premium',
      subtitle: 'Souvenir budaya berkelas untuk institusi modern',
      gradientStart: Color(0xFF5D2924),
      gradientEnd: Color(0xFF8C4A35),
    ),
    (
      title: 'Plakat Custom Corporate',
      subtitle: 'Desain personal dengan identitas perusahaan',
      gradientStart: Color(0xFF6C4A1C),
      gradientEnd: Color(0xFFB6863A),
    ),
    (
      title: 'Handmade Pengrajin Lokal',
      subtitle: 'Diproduksi detail oleh artisan Nusantara',
      gradientStart: Color(0xFF374026),
      gradientEnd: Color(0xFF6B7B45),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      final next = (_currentIndex + 1) % _banners.length;
      if (!_controller.hasClients) {
        return;
      }
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _controller,
            itemCount: _banners.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final banner = _banners[index];
              return Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: LuxuryCard(
                  padding: EdgeInsets.zero,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      gradient: LinearGradient(
                        colors: [banner.gradientStart, banner.gradientEnd],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          banner.title,
                          style: Theme.of(
                            context,
                          ).textTheme.titleLarge?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          banner.subtitle,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _banners.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentIndex == index ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _currentIndex == index
                    ? AppColors.brassGold
                    : AppColors.brassGold.withValues(alpha: 0.36),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
