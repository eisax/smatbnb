// ignore_for_file: invalid_use_of_protected_member
import 'package:smatbnb/core/theme.dart';
import 'package:smatbnb/data/model/system_settings_model.dart';
import 'package:smatbnb/exports/main_export.dart';
import 'package:smatbnb/modules/chat/chat_list_screen.dart';
import 'package:smatbnb/modules/chat_optimisation/chat_screen_new.dart';
import 'package:smatbnb/modules/home/home_screen.dart';
import 'package:smatbnb/modules/personalized/personalized_property_screen.dart';
import 'package:smatbnb/modules/proprties/my_properties_screen.dart';
import 'package:smatbnb/modules/userprofile/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

List<PropertyModel> myPropertylist = [];
Map<String, dynamic> searchbody = {};
String selectedcategoryId = '0';
String selectedcategoryName = '';
dynamic selectedCategory;

//this will set when i will visit in any category
dynamic currentVisitingCategoryId = '';
dynamic currentVisitingCategory = '';

List<int> navigationStack = [0];

ScrollController homeScreenController = ScrollController();
ScrollController chatScreenController = ScrollController();
ScrollController sellScreenController = ScrollController();
ScrollController rentScreenController = ScrollController();
ScrollController soldScreenController = ScrollController();
ScrollController rentedScreenController = ScrollController();
ScrollController profileScreenController = ScrollController();
ScrollController agentsListScreenController = ScrollController();
ScrollController faqsListScreenController = ScrollController();
ScrollController cityScreenController = ScrollController();

List<ScrollController> controllerList = [
  faqsListScreenController,
  agentsListScreenController,
  homeScreenController,
  chatScreenController,
  if (propertyScreenCurrentPage == 0) ...[
    sellScreenController,
  ] else if (propertyScreenCurrentPage == 1) ...[
    rentScreenController,
  ] else if (propertyScreenCurrentPage == 2) ...[
    soldScreenController,
  ] else if (propertyScreenCurrentPage == 3) ...[
    rentedScreenController,
  ],
  profileScreenController,
];

//
class MainActivity extends StatefulWidget {
  const MainActivity({required this.from, super.key});

  final String from;

  @override
  State<MainActivity> createState() => MainActivityState();

  static Route<dynamic> route(RouteSettings routeSettings) {
    final arguments = routeSettings.arguments as Map? ?? {};
    return CupertinoPageRoute(
      builder: (_) =>
          MainActivity(from: arguments['from'] as String? ?? 'main'),
    );
  }
}

class _ProfileQuickAction extends StatelessWidget {
  const _ProfileQuickAction({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.iconColor,
    required this.textColor,
  });

  final String label;
  final String icon;
  final VoidCallback onTap;
  final Color iconColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: SizedBox(
        width: 80,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            UiUtils.getSvg(icon, color: iconColor),
            const SizedBox(height: 6),
            CustomText(
              label,
              color: textColor,
              fontSize: 10,
              maxLines: 2,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _AiAskScreen extends StatelessWidget {
  const _AiAskScreen();

  @override
  Widget build(BuildContext context) {
    return const ChatScreenNew(
      profilePicture: '',
      userName: 'AI Assistant',
      propertyImage: '',
      proeprtyTitle: 'Ask anything',
      userId: '0',
      propertyId: '0',
      isBlockedByMe: false,
      isBlockedByUser: false,
      from: 'ai_ask',
    );
  }
}

class MainActivityState extends State<MainActivity>
    with TickerProviderStateMixin {
  int currtab = 0;
  final List<dynamic> _pageHistory = [];
  late PageController pageController;
  DateTime? currentBackPressTime;

  // Artboard? artboard;
  bool? isReverse;

  // StateMachineController? _controller;
  bool isAddMenuOpen = false;
  int rotateAnimationDurationMs = 2000;
  bool showSellRentButton = false;

  ///Animation for sell and rent button
  ///
  late var plusAnimationController = AnimationController(
    duration: const Duration(milliseconds: 400),
    vsync: this,
  );
  late final AnimationController _forSellAnimationController =
      AnimationController(
    vsync: this,
    duration: const Duration(
      milliseconds: 400,
    ),
    reverseDuration: const Duration(
      milliseconds: 400,
    ),
  );
  late final AnimationController _forRentController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
    reverseDuration: const Duration(milliseconds: 300),
  );

  ///END: Animation for sell and rent button
  late final Animation<double> _sellTween =
      Tween<double>(begin: -50, end: 80).animate(
    CurvedAnimation(
      parent: _forSellAnimationController,
      curve: Curves.easeIn,
    ),
  );
  late final Animation<double> _rentTween =
      Tween<double>(begin: -50, end: 30).animate(
    CurvedAnimation(parent: _forRentController, curve: Curves.easeIn),
  );

  bool isChecked = false;

  void _showProfileBottomSheet(BuildContext context) {
    final bg = context.color.secondaryColor;
    final iconColor = context.color.tertiaryColor;
    final textColor = context.color.textColorDark;
    showModalBottomSheet<dynamic>(
      context: context,
      showDragHandle: true,
      backgroundColor: bg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          width: double.infinity,
          child: Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _ProfileQuickAction(
                label: UiUtils.translate(context, 'editProfile'),
                icon: AppIcons.profile,
                iconColor: iconColor,
                textColor: textColor,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.pushNamed(
                    context,
                    Routes.completeProfile,
                    arguments: {'from': 'profile'},
                  );
                },
              ),
              _ProfileQuickAction(
                label: UiUtils.translate(context, 'myProperty'),
                icon: AppIcons.properties,
                iconColor: iconColor,
                textColor: textColor,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.of(context).push(
                    MaterialPageRoute<dynamic>(
                      builder: (_) => const PropertiesScreen(),
                    ),
                  );
                },
              ),
              _ProfileQuickAction(
                label: 'Add Property',
                icon: AppIcons.properties,
                iconColor: iconColor,
                textColor: textColor,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.pushNamed(
                    context,
                    Routes.selectPropertyTypeScreen,
                    arguments: {
                      'type': PropertyAddType.property,
                    },
                  );
                },
              ),
              _ProfileQuickAction(
                label: UiUtils.translate(context, 'subscription'),
                icon: AppIcons.subscription,
                iconColor: iconColor,
                textColor: textColor,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.pushNamed(
                    context,
                    Routes.subscriptionPackageListRoute,
                  );
                },
              ),
              _ProfileQuickAction(
                label: UiUtils.translate(context, 'transactionHistory'),
                icon: AppIcons.transaction,
                iconColor: iconColor,
                textColor: textColor,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.pushNamed(
                    context,
                    Routes.transactionHistory,
                  );
                },
              ),
              _ProfileQuickAction(
                label: UiUtils.translate(context, 'personalized'),
                icon: AppIcons.magic,
                iconColor: iconColor,
                textColor: textColor,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.pushNamed(
                    context,
                    Routes.personalizedPropertyScreen,
                    arguments: {
                      'type': PersonalizedVisitType.normal,
                    },
                  );
                },
              ),
              _ProfileQuickAction(
                label: UiUtils.translate(context, 'language'),
                icon: AppIcons.language,
                iconColor: iconColor,
                textColor: textColor,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.pushNamed(
                    context,
                    Routes.languageListScreenRoute,
                  );
                },
              ),
              _ProfileQuickAction(
                label: UiUtils.translate(context, 'notifications'),
                icon: AppIcons.notification,
                iconColor: iconColor,
                textColor: textColor,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.pushNamed(
                    context,
                    Routes.notificationPage,
                  );
                },
              ),
              _ProfileQuickAction(
                label: UiUtils.translate(context, 'favorites'),
                icon: AppIcons.favorites,
                iconColor: iconColor,
                textColor: textColor,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.pushNamed(
                    context,
                    Routes.favoritesScreen,
                  );
                },
              ),
              _ProfileQuickAction(
                label: UiUtils.translate(context, 'aboutUs'),
                icon: AppIcons.aboutUs,
                iconColor: iconColor,
                textColor: textColor,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.pushNamed(
                    context,
                    Routes.profileSettings,
                    arguments: {
                      'title': UiUtils.translate(context, 'aboutUs'),
                      'param': Api.aboutApp,
                    },
                  );
                },
              ),
              _ProfileQuickAction(
                label: UiUtils.translate(context, 'termsConditions'),
                icon: AppIcons.terms,
                iconColor: iconColor,
                textColor: textColor,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.pushNamed(
                    context,
                    Routes.profileSettings,
                    arguments: {
                      'title': UiUtils.translate(context, 'termsConditions'),
                      'param': Api.termsAndConditions,
                    },
                  );
                },
              ),
              _ProfileQuickAction(
                label: UiUtils.translate(context, 'privacyPolicy'),
                icon: AppIcons.privacy,
                iconColor: iconColor,
                textColor: textColor,
                onTap: () async {
                  Navigator.pop(ctx);
                  await Navigator.pushNamed(
                    context,
                    Routes.profileSettings,
                    arguments: {
                      'title': UiUtils.translate(context, 'privacyPolicy'),
                      'param': Api.privacyPolicy,
                    },
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();

    plusAnimationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    if (appSettings.isUserActive == false) {
      Future.delayed(
        Duration.zero,
        () {
          HiveUtils.logoutUser(context, onLogout: () {});
        },
      );
    }

    GuestChecker.setContext(context);
    GuestChecker.set('main_activity', isGuest: HiveUtils.isGuest());
    final settings = context.read<FetchSystemSettingsCubit>();
    if (!const bool.fromEnvironment(
      'force-disable-demo-mode',
    )) {
      Constant.isDemoModeOn =
          settings.getSetting(SystemSetting.demoMode) as bool? ?? false;
    }
    final numberWithSuffix =
        settings.getSetting(SystemSetting.numberWithSuffix);
    if (numberWithSuffix == '1') {
      Constant.isNumberWithSuffix = true;
    } else {
      Constant.isNumberWithSuffix = false;
    }

    if (Constant.isDemoModeOn) {
      HiveUtils.setLocation(
        city: 'Harare',
        state: 'Harare',
        country: 'Zimbabwe',
        latitude: AppSettings.latitude,
        longitude: AppSettings.longitude,
        placeId: 'ChIJF28LAAniUDkRpnQHr1jzd3A',
        radius: AppSettings.maxRadius,
      );
    }

    ///this will check if your profile is complete or not if it is incomplete it will redirect you to the edit profile page
    // completeProfileCheck();

    ///This will check for update
    versionCheck(settings);

    /// Instead of showing location dialog at first open, prompt for Personalized feed setup once
    if (GuestChecker.value == false) {
      _maybeShowPersonalizedOnboarding();
    }

//This will init page controller
    initPageController();
  }

  void _maybeShowPersonalizedOnboarding() {
    // If no personalized categories chosen yet, take user to personalized setup
    if ((personalizedInterestSettings.categoryIds).isEmpty) {
      Future.delayed(
        Duration.zero,
        () {
          Navigator.pushNamed(
            context,
            Routes.personalizedPropertyScreen,
            arguments: {
              'type': PersonalizedVisitType.firstTime,
            },
          );
        },
      );
    }
  }

  void addHistory(int index) {
    final stack = navigationStack;

    if (stack.last != index) {
      if (index == 1 || index == 3) {
        if (GuestChecker.value == false) {
          stack.add(index);
          navigationStack = stack;
        }
      } else {
        stack.add(index);
        navigationStack = stack;
      }
    }

    setState(() {});
  }

  void initPageController() {
    pageController = PageController()
      ..addListener(() {
        _pageHistory.insert(0, pageController.page);
      });
  }

  void completeProfileCheck() {
    if (HiveUtils.getUserDetails().name == '' ||
        HiveUtils.getUserDetails().email == '') {
      Future.delayed(
        const Duration(milliseconds: 100),
        () {
          Navigator.pushReplacementNamed(
            context,
            Routes.completeProfile,
            arguments: {'from': 'login'},
          );
        },
      );
    }
  }

  Future<void> versionCheck(settings) async {
    var remoteVersion = settings.getSetting(
      Platform.isIOS ? SystemSetting.iosVersion : SystemSetting.androidVersion,
    );
    final remote = remoteVersion;

    final forceUpdate = settings.getSetting(SystemSetting.forceUpdate);

    final packageInfo = await PackageInfo.fromPlatform();

    final current = packageInfo.version;

    final currentVersion = HelperUtils.comparableVersion(packageInfo.version);
    if (remoteVersion == null) {
      return;
    }
    remoteVersion = HelperUtils.comparableVersion(
      remoteVersion?.toString() ?? '',
    );

    if ((remoteVersion > currentVersion) as bool? ?? false) {
      Constant.isUpdateAvailable = true;
      Constant.newVersionNumber = settings
              .getSetting(
                Platform.isIOS
                    ? SystemSetting.iosVersion
                    : SystemSetting.androidVersion,
              )
              ?.toString() ??
          '';

      Future.delayed(
        Duration.zero,
        () {
          if (forceUpdate == '1') {
            ///This is force update
            UiUtils.showBlurredDialoge(
              context,
              dialog: BlurredDialogBox(
                onAccept: () async {
                  if (Platform.isAndroid) {
                    await launchUrl(
                      Uri.parse(
                        Constant.playstoreURLAndroid,
                      ),
                      mode: LaunchMode.externalApplication,
                    );
                  } else {
                    await launchUrl(
                      Uri.parse(
                        Constant.appstoreURLios,
                      ),
                      mode: LaunchMode.externalApplication,
                    );
                  }
                },
                backAllowedButton: false,
                svgImagePath: AppIcons.update,
                isAcceptContainesPush: true,
                svgImageColor: context.color.tertiaryColor,
                showCancleButton: false,
                title: 'updateAvailable'.translate(context),
                acceptTextColor: context.color.buttonColor,
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomText('$current>$remote'),
                    CustomText(
                      'newVersionAvailableForce'.translate(context),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          } else {
            UiUtils.showBlurredDialoge(
              context,
              dialog: BlurredDialogBox(
                onAccept: () async {
                  if (Platform.isAndroid) {
                    await launchUrl(
                      Uri.parse(
                        Constant.playstoreURLAndroid,
                      ),
                      mode: LaunchMode.externalApplication,
                    );
                  } else {
                    await launchUrl(
                      Uri.parse(
                        Constant.appstoreURLios,
                      ),
                      mode: LaunchMode.externalApplication,
                    );
                  }
                },
                svgImagePath: AppIcons.update,
                svgImageColor: context.color.tertiaryColor,
                showCancleButton: true,
                title: 'updateAvailable'.translate(context),
                content: CustomText(
                  'newVersionAvailable'.translate(context),
                ),
              ),
            );
          }
        },
      );
    }
  }

  void locationSetCheck() {
    if (HiveUtils.isShowChooseLocationDialoge() &&
        !HiveUtils.isLocationFilled()) {
      Future.delayed(
        Duration.zero,
        () {
          UiUtils.showBlurredDialoge(
            context,
            dialog: BlurredDialogBox(
              title: UiUtils.translate(context, 'setLocation'),
              content: StatefulBuilder(
                builder: (context, update) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomText(
                        UiUtils.translate(
                          context,
                          'setLocationforBetter',
                        ),
                        maxLines: 3,
                        textAlign: TextAlign.center,
                      ),
                      Row(
                        children: [
                          Checkbox(
                            fillColor: WidgetStateProperty.resolveWith(
                              (Set<WidgetState> states) {
                                if (states.contains(WidgetState.selected)) {
                                  return context.color.tertiaryColor;
                                } else {
                                  return context.color.primaryColor;
                                }
                              },
                              // context.color.primaryColor,
                            ),
                            value: isChecked,
                            onChanged: (value) {
                              isChecked = value ?? false;
                              update(() {});
                            },
                          ),
                          const SizedBox(
                            width: 5,
                          ),
                          CustomText(
                            UiUtils.translate(context, 'dontshowagain'),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
              isAcceptContainesPush: true,
              onCancel: () {
                if (isChecked == true) {
                  HiveUtils.dontShowChooseLocationDialoge();
                }
              },
              onAccept: () async {
                if (isChecked == true) {
                  HiveUtils.dontShowChooseLocationDialoge();
                }
                Navigator.pop(context);

                await Navigator.pushNamed(
                  context,
                  Routes.completeProfile,
                  arguments: {
                    'from': 'chooseLocation',
                    'navigateToHome': true,
                  },
                );
              },
            ),
          );
        },
      );
    }
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  late List<Widget> pages = [
    HomeScreen(from: widget.from),
    const ChatListScreen(),
    const _AiAskScreen(),
    const ProfileScreen(),
  ];

  bool isProfileCompleted = HiveUtils.getUserDetails().email != '' &&
      HiveUtils.getUserDetails().mobile != '' &&
      HiveUtils.getUserDetails().name != '' &&
      HiveUtils.getUserDetails().address != '' &&
      HiveUtils.getUserDetails().profile != '';

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final length = navigationStack.length;
        if (length == 1 && navigationStack[0] == 0) {
          final now = DateTime.now();
          if (currentBackPressTime == null ||
              now.difference(currentBackPressTime!) >
                  const Duration(seconds: 2)) {
            currentBackPressTime = now;
            await Fluttertoast.showToast(
              msg: 'pressAgainToExit'.translate(context),
            );
            return Future.value(false);
          }
        } else {
          //This will put our page on previous page.
          final secondLast = navigationStack[length - 2];
          navigationStack.removeLast();
          pageController.jumpToPage(secondLast);
          setState(() {});
          return Future.value(false);
        }

        Future.delayed(Duration.zero, () {
          SystemChannels.platform.invokeMethod('SystemNavigator.pop');
        });
      },
      child: Scaffold(
        backgroundColor: context.color.primaryColor,
        bottomNavigationBar:
            Constant.maintenanceMode == '1' ? null : bottomBar(),
        body: Stack(
          children: <Widget>[
            PageView(
              physics: const NeverScrollableScrollPhysics(),
              controller: pageController,
              onPageChanged: onItemSwipe,
              children: pages,
            ),
            if (Constant.maintenanceMode == '1')
              Container(
                color: Theme.of(context).colorScheme.primaryColor,
              ),
          ],
        ),
      ),
    );
  }

  void onItemTapped(int index) {
    addHistory(index);
    if (index == 2) {
      // Open AI Ask as a full-screen page without bottom navigation
      Navigator.of(context).push(
        MaterialPageRoute<dynamic>(
          builder: (_) => const _AiAskScreen(),
        ),
      );
      return;
    }

    if (index == currtab) {
      // Open AI Ask as a full-screen page without bottom navigation
      Navigator.of(context).push(
        MaterialPageRoute<dynamic>(
          builder: (_) => const _AiAskScreen(),
        ),
      );
      return;
    }

    if (index == currtab) {
      ScrollController? ctrl;
      if (index == 0) {
        ctrl = homeScreenController;
      } else if (index == 1) {
        ctrl = chatScreenController;
      } else if (index == 3) {
        ctrl = profileScreenController;
      }
      if (ctrl != null && ctrl.hasClients) {
        ctrl.animateTo(0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.bounceOut);
      }
    }
    FocusManager.instance.primaryFocus?.unfocus();
    isReverse = true;
    plusAnimationController.reverse();
    _forSellAnimationController.reverse();
    _forRentController.reverse();

    if (index != 1) {
      context.read<SearchPropertyCubit>().clearSearch();

      if (SearchScreenState.searchController.hasListeners) {
        SearchScreenState.searchController.text = '';
      }
    }
    searchbody = {};
    if (index == 3) {
      // Show the profile quick menu as a bottom modal sheet (require non-guest)
      GuestChecker.check(
        onNotGuest: () {
          _showProfileBottomSheet(context);
        },
      );
      return;
    }
    currtab = index;
    pageController.jumpToPage(currtab);
    setState(() {});
  }

  double degreesToQuarterTurns(double degrees) {
    return degrees / 90;
  }

  void onItemSwipe(int index) {
    addHistory(index);

    FocusManager.instance.primaryFocus?.unfocus();
    isReverse = true;
    plusAnimationController.reverse();
    _forSellAnimationController.reverse();
    _forRentController.reverse();

    if (index != 1) {
      context.read<SearchPropertyCubit>().clearSearch();

      if (SearchScreenState.searchController.hasListeners) {
        SearchScreenState.searchController.text = '';
      }
    }
    searchbody = {};
    setState(() {
      currtab = index;
    });
    pageController.jumpToPage(currtab);
  }

  BottomAppBar bottomBar() {
    return BottomAppBar(
      color: context.color.secondaryColor,
      child: ColoredBox(
        color: context.color.secondaryColor,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: <Widget>[
            buildBottomNavigationbarItem(
              0,
              AppIcons.home,
              UiUtils.translate(context, 'homeTab'),
            ),
            buildBottomNavigationbarItem(
              1,
              AppIcons.chat,
              UiUtils.translate(context, 'chat'),
            ),
            buildBottomNavigationbarItem(
              2,
              AppIcons.magic,
              'AI-Ask',
            ),
            buildBottomNavigationbarItem(
              3,
              AppIcons.profileOutlined,
              UiUtils.translate(context, 'profileTab'),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildBottomNavigationbarItem(
    int index,
    String svgImage,
    String title,
  ) {
    return Expanded(
      child: Material(
        type: MaterialType.transparency,
        child: GestureDetector(
          onTap: () => onItemTapped(index),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (currtab == index) ...{
                UiUtils.getSvg(svgImage, color: context.color.tertiaryColor),
              } else ...{
                UiUtils.getSvg(svgImage, color: context.color.textLightColor),
              },
              CustomText(
                title,
                textAlign: TextAlign.center,
                color: currtab == index
                    ? context.color.tertiaryColor
                    : context.color.textLightColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
