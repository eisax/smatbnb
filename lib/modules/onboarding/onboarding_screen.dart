import 'dart:typed_data';
import 'package:smatbnb/app/routes.dart';
import 'package:smatbnb/utils/Extensions/extensions.dart';
import 'package:smatbnb/utils/extensions/lib/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:smatbnb/core/theme.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final pageController = PageController();
  int currentPage = 0;

  Uint8List? data1;
  Uint8List? data2;
  Uint8List? data3;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final slides = [
      {
        'title': 'AI-Powered Property Search',
        'description':
            'Let our intelligent system recommend the best homes based on your needs.',
      },
      {
        'title': 'Smart Insights & Predictions',
        'description':
            'Get AI-generated pricing trends, neighborhood stats, and investment forecasts.',
      },
      {
        'title': 'Chat With AI Assistant',
        'description':
            'Ask anything and get instant answers — from valuation to legal steps.',
      },
    ];

    return Scaffold(
      backgroundColor: context.color.backgroundColor,
      body: SafeArea(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    context.color.tertiaryColor.withOpacity(.3),
                    Colors.transparent,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),

            // PageView
            PageView.builder(
              controller: pageController,
              itemCount: slides.length,
              onPageChanged: (i) => setState(() => currentPage = i),
              itemBuilder: (_, i) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(),
                    const SizedBox(height: 30),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 30),
                      child: CustomText(
                        slides[i]['title'].toString(),
                        fontSize: context.font.extraLarge,
                        fontWeight: FontWeight.w600,
                        color: context.color.tertiaryColor,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    SizedBox(height: 15),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: CustomText(
                        slides[i]['description'].toString(),
                        textAlign: TextAlign.center,
                        fontSize: context.font.larger,
                        color: context.color.textColorDark,
                      ),
                    ),
                  ],
                );
              },
            ),

            // Bottom section
            Positioned(
              bottom: 40,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      slides.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: (i == currentPage) ? 28 : 10,
                        height: 10,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: (i == currentPage)
                              ? context.color.tertiaryColor
                              : context.color.textLightColor.withOpacity(.6),
                        ),
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      if (currentPage < slides.length - 1) {
                        pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        );
                      } else {
                        Navigator.of(context).pushNamedAndRemoveUntil(
                            Routes.login, (_) => false);
                      }
                    },
                    child: Container(
                      width: 120,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        color: context.color.tertiaryColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          currentPage == slides.length - 1
                              ? 'Get Started'
                              : 'Next',
                          style: TextStyle(
                            color: context.color.backgroundColor,
                          ),
                        ),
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
