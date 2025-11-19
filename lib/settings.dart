import 'package:smatbnb/utils/helper_utils.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';


class AppSettings {
  static const String applicationName = 'smatbnb';
  static const String androidPackageName = 'com.ozzene.felistas';
  static const String hostUrl = 'https://c1450c3539dd.ngrok-free.app/';
  static const int apiDataLoadLimit = 10;
  static const int maxCategoryShowLengthInHomeScreen = 5;
  static final String baseUrl =
      '${HelperUtils.checkHost(hostUrl)}api/';
  static const int hiddenAPIProcessDelay = 1;


  static const DeepLinkType deepLinkingType = DeepLinkType.native;
  static String? priceFormat = 'en';
  static const String shareNavigationWebUrl = 'https://c1450c3539dd.ngrok-free.app';
  static const MapType googleMapType = MapType.normal;

  static const int otpResendSecond = 120;
  static const int otpTimeOutSecond = 120;
  static const int otpResendSecondForEmail = 600;
  static const String defaultCountryCode = '263';
  static const bool disableCountrySelection = false;

  static List<HomeScreenSections> sections = [
    HomeScreenSections.search,
    HomeScreenSections.slider,
    HomeScreenSections.category,
    HomeScreenSections.nearbyProperties,
    HomeScreenSections.featuredProperties,
    HomeScreenSections.personalizedFeed,
    HomeScreenSections.featuredProjects,
    HomeScreenSections.mostLikedProperties,
    HomeScreenSections.agents,
    HomeScreenSections.project,
    HomeScreenSections.mostViewed,
    HomeScreenSections.popularCities,
  ]; 
  static const String progressLottieFile = 'loading.json';
  static const String progressLottieFileWhite = 'loading_white.json';
  static const String maintenanceModeLottieFile = 'maintenancemode.json';
  static const bool useLottieProgress = false;
  static const String notificationChannel = 'basic_channel';
  static int uploadImageQuality = 50; 


  static String enabledPaymentGatway = '';
  static String razorpayKey = '';
  static String paystackKey = ''; 
  static String paystackCurrency = '';
  static String paypalClientId = '';
  static String paypalServerKey = ''; 
  static bool isSandBoxMode = true;
  static String paypalCancelURL = '';
  static String paypalReturnURL = '';
  static String stripeCurrency = '';
  static String stripePublishableKey = '';
  static String stripeSecrateKey = '';
  static String otpServiceProvider = '';

  static String iOSAppId = '';
  static String playstoreURLAndroid = '';
  static String appstoreURLios = '';

  static bool isVerificationRequired = false;

  static String currencyCode = '';
  static String currencySymbol = '';

  // Default to Harare coordinates as a safe fallback
  static String latitude = '-17.8252';
  static String longitude = '31.0335';
  static String minRadius = '';
  static String maxRadius = '';

  static List<Map<String, dynamic>> bankTransferDetails = [];
}

enum HomeScreenSections {
  search,
  slider,
  personalizedFeed,
  nearbyProperties,
  featuredProperties,
  mostLikedProperties,
  popularCities,
  agents,
  mostViewed,
  category,
  project,
  featuredProjects,
}

enum DeepLinkType { native }
