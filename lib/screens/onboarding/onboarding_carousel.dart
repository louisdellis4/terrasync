import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../providers/app_state_provider.dart';

class OnboardingCarousel extends StatefulWidget {
  const OnboardingCarousel({super.key});
  @override
  State<OnboardingCarousel> createState() => _OnboardingCarouselState();
}

class _OnboardingCarouselState extends State<OnboardingCarousel> {
  final _ctrl = PageController();
  int _page = 0;

  static const _slides = [
    _Slide('🗺️', 'Localisez votre parcelle',
        'Placez un repère sur la carte et obtenez immédiatement les données climatiques, pédologiques et topographiques.',
        'Locate your parcel',
        'Drop a pin on the map and instantly get climate, soil and topographic data.'),
    _Slide('🌳', 'Recommandations adaptées',
        'Recevez des scénarios agroforestiers personnalisés selon votre sol, vos cultures et vos objectifs.',
        'Tailored recommendations',
        'Receive personalized agroforestry scenarios based on your soil, crops and goals.'),
    _Slide('💰', 'Identifiez vos financements',
        'Découvrez les aides disponibles : PAC, Plan Relance Haies, Label Bas-Carbone et bien plus.',
        'Identify your funding',
        'Discover available grants: CAP, Hedgerow Plan, Low-Carbon Label and more.'),
  ];

  void _finish(BuildContext context) async {
    final appState = context.read<AppStateProvider>();
    await appState.markOnboardingDone();
    if (context.mounted) {
      Navigator.of(context).pushReplacementNamed(Routes.login);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final lang = appState.lang;
    final isLast = _page == _slides.length - 1;

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('TerraSync', style: AppTheme.title.copyWith(fontSize: 18)),
                  TextButton(
                    onPressed: () => _finish(context),
                    child: Text(lang == 'fr' ? 'Passer' : 'Skip',
                        style: const TextStyle(color: AppColors.muted, fontSize: 14)),
                  ),
                ],
              ),
            ),
            // Pages
            Expanded(
              child: PageView.builder(
                controller: _ctrl,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: _slides.length,
                itemBuilder: (_, i) => _SlideWidget(slide: _slides[i], lang: lang),
              ),
            ),
            // Dots + button
            Padding(
              padding: EdgeInsets.fromLTRB(24, 0, 24, MediaQuery.of(context).padding.bottom + 24),
              child: Column(
                children: [
                  SmoothPageIndicator(
                    controller: _ctrl,
                    count: _slides.length,
                    effect: ExpandingDotsEffect(
                      dotHeight: 8,
                      dotWidth: 8,
                      expansionFactor: 3,
                      activeDotColor: AppColors.greenAccent,
                      dotColor: AppColors.borderLight,
                    ),
                  ),
                  const SizedBox(height: 24),
                  GestureDetector(
                    onTap: () {
                      if (isLast) {
                        _finish(context);
                      } else {
                        _ctrl.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
                      }
                    },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        color: isLast ? AppColors.gold : AppColors.green,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: (isLast ? AppColors.gold : AppColors.green).withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 4))],
                      ),
                      child: Text(
                        isLast ? (lang == 'fr' ? 'Commencer' : 'Get Started') : (lang == 'fr' ? 'Suivant' : 'Next'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.white, fontSize: 17, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Slide {
  final String emoji, titleFr, subFr, titleEn, subEn;
  const _Slide(this.emoji, this.titleFr, this.subFr, this.titleEn, this.subEn);
  String title(String lang) => lang == 'fr' ? titleFr : titleEn;
  String sub(String lang) => lang == 'fr' ? subFr : subEn;
}

class _SlideWidget extends StatelessWidget {
  final _Slide slide;
  final String lang;
  const _SlideWidget({required this.slide, required this.lang});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 20, 32, 20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(color: AppColors.greenPale, shape: BoxShape.circle),
            child: Center(child: Text(slide.emoji, style: const TextStyle(fontSize: 64))),
          ),
          const SizedBox(height: 40),
          Text(slide.title(lang), style: AppTheme.title.copyWith(fontSize: 26), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          Text(slide.sub(lang), style: const TextStyle(fontSize: 15, color: AppColors.muted, height: 1.6), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
