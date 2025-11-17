import 'package:smatbnb/exports/main_export.dart';
import 'package:flutter/material.dart';
import 'package:smatbnb/firebase_options.dart';

PersonalizedInterestSettings personalizedInterestSettings =
    PersonalizedInterestSettings.empty();
AppSettingsDataModel appSettings = fallbackSettingAppSettings;

Future<void> initApp() async {
  await HiveUtils.initBoxes();
  Api.initInterceptors();
  SomethingWentWrong.asGlobalErrorBuilder();

  if (Firebase.apps.isNotEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } else {
    await Firebase.initializeApp();
  }

  FirebaseMessaging.onBackgroundMessage(
    NotificationService.onBackgroundMessageHandler,
  );

  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp])
      .then((_) async {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
    );
    await LoadAppSettings().load(initBox: false);
    runApp(const EntryPoint());
  });
}

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  @override
  void initState() {
    context.read<LanguageCubit>().loadCurrentLanguage();
    final currentTheme = HiveUtils.getCurrentTheme();

    NotificationService.init(context);

    context.read<AppThemeCubit>().changeTheme(currentTheme);

    APICallTrigger.onTrigger(
      () {
        context.read<LikedPropertiesCubit>().emptyCubit();

        loadInitialData(
          context,
          loadWithoutDelay: true,
        );
      },
    );

    UiUtils.setContext(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeepLinkManager.initDeepLinks(context);
    });
    super.initState();
  }

  @override
  void dispose() {
    DeepLinkManager.dispose(); 
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentTheme = context.watch<AppThemeCubit>().state.appTheme;
    return BlocListener<GetApiKeysCubit, GetApiKeysState>(
      listener: (context, state) {
        context.read<GetApiKeysCubit>().setAPIKeys();
      },
      child: BlocBuilder<LanguageCubit, LanguageState>(
        builder: (context, languageState) {
          return MaterialApp(
            initialRoute: Routes.splash,
            navigatorKey: Constant.navigatorKey,
            title: Constant.appName,
            debugShowCheckedModeBanner: false,
            onGenerateRoute: Routes.onGenerateRouted,
            theme: appThemeData[currentTheme],
            builder: (context, child) {
              ErrorFilter.setContext(context);
              TextDirection direction;
              if (languageState is LanguageLoader) {
                if (languageState.isRTL) {
                  direction = TextDirection.rtl;
                } else {
                  direction = TextDirection.ltr;
                }
              } else {
                direction = TextDirection.ltr;
              }
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.noScaling,

                ),
                child: Directionality(
                  textDirection: direction,
                  child: child!,
                ),
              );
            },
            localizationsDelegates: const [
              AppLocalization.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            locale: loadLocalLanguageIfFail(languageState),
          );
        },
      ),
    );
  }

  Locale loadLocalLanguageIfFail(LanguageState state) {
    if (state is LanguageLoader) {
      return Locale(state.languageCode.toString());
    } else if (state is LanguageLoadFail) {
      return const Locale('en');
    } else {
      return const Locale('en');
    }
  }
}

void loadInitialData(
  BuildContext context, {
  bool? loadWithoutDelay,
  bool? forceRefresh,
}) {
  if (context.read<FetchCategoryCubit>().state is! FetchCategorySuccess) {
    context.read<FetchCategoryCubit>().fetchCategories(
          loadWithoutDelay: loadWithoutDelay,
          forceRefresh: forceRefresh,
        );
  }
  context.read<FetchNearbyPropertiesCubit>().fetch(
        loadWithoutDelay: loadWithoutDelay,
        forceRefresh: forceRefresh,
      );
  context.read<FetchCityCategoryCubit>().fetchCityCategory(
        loadWithoutDelay: loadWithoutDelay,
        forceRefresh: forceRefresh,
      );

  if (context.read<AuthenticationCubit>().isAuthenticated()) {
    context.read<GetChatListCubit>().setContext(context);
    context.read<GetChatListCubit>().fetch(forceRefresh: forceRefresh ?? false);
    context.read<FetchPersonalizedPropertyList>().fetch(
          loadWithoutDelay: loadWithoutDelay,
          forceRefresh: forceRefresh,
        );

    PersonalizedFeedRepository().getUserPersonalizedSettings().then((value) {
      personalizedInterestSettings = value;
    });
  }

  GuestChecker.listen().addListener(() {
    if (GuestChecker.value == false) {
      PersonalizedFeedRepository().getUserPersonalizedSettings().then((value) {
        personalizedInterestSettings = value;
      });
    }
  });
}
