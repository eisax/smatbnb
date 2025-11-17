// ignore_for_file: public_member_api_docs, sort_constructors_first

import 'dart:developer';
import 'package:smatbnb/core/theme.dart';
import 'package:smatbnb/data/cubits/fetch_home_page_data_cubit.dart';
import 'package:smatbnb/data/cubits/property/fetch_premium_properties_cubit.dart';
import 'package:smatbnb/data/cubits/property/home_infinityscroll_cubit.dart';
import 'package:smatbnb/data/model/category.dart';
import 'package:smatbnb/data/model/home_page_data_model.dart';
import 'package:smatbnb/data/model/system_settings_model.dart';
import 'package:smatbnb/exports/main_export.dart';
import 'package:smatbnb/modules/home/widgets/property_card_big.dart';
import 'package:smatbnb/modules/home/widgets/category_card.dart';
import 'package:smatbnb/modules/home/widgets/custom_refresh_indicator.dart';
import 'package:smatbnb/modules/home/widgets/header_card.dart';
import 'package:smatbnb/modules/home/widgets/home_search.dart';
import 'package:smatbnb/modules/home/widgets/home_shimmers.dart';
import 'package:smatbnb/modules/home/widgets/location_widget.dart';
import 'package:smatbnb/modules/proprties/view_all.dart';
import 'package:smatbnb/utils/admob/banner_ad_load_widget.dart';
import 'package:smatbnb/utils/extensions/lib/iterable.dart';
import 'package:smatbnb/utils/network/network_availability.dart';
import 'package:smatbnb/utils/sliver_grid_delegate_with_fixed_cross_axis_count_and_fixed_height.dart';
import 'package:flutter/material.dart';

const double sidePadding = 18;

class HomeScreen extends StatefulWidget {
  final String? from;

  const HomeScreen({super.key, this.from});

  @override
  HomeScreenState createState() => HomeScreenState();

  static Route<dynamic> route(RouteSettings routeSettings) {
    final arguments = routeSettings.arguments! as Map;
    return CupertinoPageRoute(
      builder: (_) => HomeScreen(from: arguments['from'] as String),
    );
  }
}

class HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin, AutomaticKeepAliveClientMixin<HomeScreen> {
  @override
  bool get wantKeepAlive => true;

  var isAlreadyShowingLocationDialog = false;

  @override
  void initState() {
    context.read<FetchHomePageDataCubit>().fetch(
          forceRefresh: false,
        );
    context.read<HomePageInfinityScrollCubit>().fetch();

    if (GuestChecker.value == false) {
      context.read<GetApiKeysCubit>().fetch();
    }

    initializeSettings();
    addPageScrollListener();
    super.initState();
  }

  void initializeSettings() {
    final settingsCubit = context.read<FetchSystemSettingsCubit>();

    if (!const bool.fromEnvironment(
      'force-disable-demo-mode',
    )) {
      Constant.isDemoModeOn =
          settingsCubit.getSetting(SystemSetting.demoMode) as bool? ?? false;
    }
  }

  void addPageScrollListener() {
    homeScreenController.addListener(pageScrollListener);
  }

  void pageScrollListener() {
    ///This will load data on page end
    if (homeScreenController.isEndReached()) {
      if (mounted) {
        if (context.read<HomePageInfinityScrollCubit>().hasMoreData()) {
          context.read<HomePageInfinityScrollCubit>().fetchMore();
        }
      }
    }
  }

  Future<void> _handleSeeAllTap<
      C extends StateStreamable<S>,
      S,
      I,
      P,
      Success extends PropertySuccessStateWireframe,
      F extends PropertyErrorStateWireframe>({
    required String title,
    required C Function() getCubit,
    required bool Function(S state) isSuccessState,
    required Future<void> Function({bool forceRefresh}) fetchData,
  }) async {
    final stateMap = StateMap<I, P, Success, F>();

    ViewAllScreen<C, S>(
      title: title.translate(context),
      map: stateMap,
    ).open(context);

    final cubit = getCubit();
    if (!isSuccessState(cubit.state)) {
      await fetchData(forceRefresh: true);
    }
  }

  Future<void> _onTapPremiumSeeAll({required String title}) async {
    await _handleSeeAllTap<
        FetchPremiumPropertiesCubit,
        FetchPremiumPropertiesState,
        FetchPremiumPropertiesInitial,
        FetchPremiumPropertiesInProgress,
        FetchPremiumPropertiesSuccess,
        FetchPremiumPropertiesFailure>(
      title: title,
      getCubit: () => context.read<FetchPremiumPropertiesCubit>(),
      isSuccessState: (state) => state is FetchPremiumPropertiesSuccess,
      fetchData: ({bool forceRefresh = false}) => context
          .read<FetchPremiumPropertiesCubit>()
          .fetch(forceRefresh: forceRefresh),
    );
  }

  Future<void> _onTapMostViewedSeeAll({required String title}) async {
    await _handleSeeAllTap<
        FetchMostViewedPropertiesCubit,
        FetchMostViewedPropertiesState,
        FetchMostViewedPropertiesInitial,
        FetchMostViewedPropertiesInProgress,
        FetchMostViewedPropertiesSuccess,
        FetchMostViewedPropertiesFailure>(
      title: title,
      getCubit: () => context.read<FetchMostViewedPropertiesCubit>(),
      isSuccessState: (state) => state is FetchMostViewedPropertiesSuccess,
      fetchData: ({bool forceRefresh = false}) => context
          .read<FetchMostViewedPropertiesCubit>()
          .fetch(forceRefresh: forceRefresh),
    );
  }

  Future<void> _onTapChangeLocation() async {
    FocusManager.instance.primaryFocus?.unfocus();

    final placeMark = await Navigator.pushNamed(
      context,
      Routes.chooseLocaitonMap,
      arguments: {
        'from': 'home_location',
      },
    ) as Map?;
    try {
      final latlng = placeMark?['latlng'] as LatLng;
      final place = placeMark?['place'] as Placemark;
      final radius = placeMark?['radius'] as String? ?? '';

      await HiveUtils.setLocation(
        city: place.locality ?? '',
        state: place.administrativeArea ?? '',
        latitude: latlng.latitude.toString(),
        longitude: latlng.longitude.toString(),
        country: place.country ?? '',
        placeId: place.postalCode ?? '',
        radius: radius,
      );
    } catch (e) {
      log(e.toString());
    }
  }

  Future<void> _onRefresh() async {
    await CheckInternet.check(
      onInternet: () async {
        await context.read<FetchHomePageDataCubit>().fetch(
              forceRefresh: true,
            );

        await context.read<HomePageInfinityScrollCubit>().fetch();
      },
      onNoInternet: () {
        return HelperUtils.showSnackBarMessage(
          context,
          'noInternet'.translate(context),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    // final homeScreenState = homeStateListener.listen(context);
    HiveUtils.getJWT()?.log('JWT');

    ///
    return Scaffold(
      appBar: AppBar(
        systemOverlayStyle:
            UiUtils.getSystemUiOverlayStyle(context: context).copyWith(
          statusBarColor: context.color.primaryColor,
          statusBarIconBrightness: context.color.brightness == Brightness.dark
              ? Brightness.light
              : Brightness.dark,
        ),
        backgroundColor: context.color.primaryColor,
        leadingWidth: context.screenWidth * .9,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: EdgeInsetsDirectional.only(
            start: sidePadding.rw(context),
          ),
          child: const LocationWidget(),
        ),
      ),
      backgroundColor: context.color.primaryColor,
      body: CustomRefreshIndicator(
        onRefresh: _onRefresh,
        child: Builder(
          builder: (context) {
            return BlocBuilder<FetchSystemSettingsCubit,
                FetchSystemSettingsState>(
              builder: (context, state) {
                return SingleChildScrollView(
                  controller: homeScreenController,
                  physics: Constant.scrollPhysics,
                  padding: EdgeInsets.symmetric(
                    vertical: MediaQuery.of(context).padding.top,
                  ),
                  child: Column(
                    children: [
                      // Fixed sections that should always be at the top
                      const HomeSearchField(), // Search section
                      BlocConsumer<FetchHomePageDataCubit,
                          FetchHomePageDataState>(
                        listener: (context, state) {
                          if (state is FetchHomePageDataSuccess &&
                              state.refreshing != true &&
                              state.homePageDataModel
                                      .homePageLocationDataAvailable ==
                                  false) {
                            showNoDataAtLocation(context);
                          }
                        },
                        builder: (homeContext, homeState) {
                          if (homeState is FetchHomePageDataLoading) {
                            return const HomeShimmer();
                          }
                          if (homeState is FetchHomePageDataSuccess) {
                            final home = homeState.homePageDataModel;
                            return BlocProvider(
                              create: (context) => FetchHomePageDataCubit(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  ...(home.originalSections ??
                                          <HomePageSection>[])
                                      .mapIndexed<HomePageSection, Widget>(
                                          (section, index) {
                                    switch (section.type) {
                                      case 'most_viewed_properties_section':
                                        return mostViewedProperties(
                                          title: home.originalSections?[index]
                                                  .title ??
                                              UiUtils.translate(
                                                context,
                                                'mostPopular',
                                              ),
                                          mostViewedProperties:
                                              home.mostViewedProperties ?? [],
                                        );
                                      case 'categories_section':
                                        return categoryWidget(
                                          categories:
                                              home.categoriesSection ?? [],
                                          title: home.originalSections?[index]
                                                  .title ??
                                              'categories'.translate(context),
                                        );
                                      default:
                                        return const SizedBox.shrink();
                                    }
                                  }),
                                ],
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                      ),
                      Column(
                        children: [
                          const SizedBox(height: 20),
                          const BannerAdWidget(),
                          allProperties(context: context),
                        ],
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> showNoDataAtLocation(BuildContext context) {
    if (HiveUtils.isGuest()) return Future.value();
    if (isAlreadyShowingLocationDialog) return Future.value();
    isAlreadyShowingLocationDialog = true;
    return UiUtils.showBlurredDialoge(
      context,
      dialog: BlurredDialogBox(
        title: 'nodatafound'.translate(context),
        titleColor: context.color.tertiaryColor,
        titleWeight: FontWeight.w600,
        showAcceptButton: false,
        showCancleButton: false,
        svgImagePath: AppIcons.no_data_found,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomText(
              'noDataFoundAtThisLocation'.translate(context),
              fontSize: context.font.large,
              color: context.color.textColorDark,
              textAlign: TextAlign.center,
              fontWeight: FontWeight.w500,
            ),
            const SizedBox(
              height: 10,
            ),
            UiUtils.buildButton(
              context,
              buttonTitle: 'changeLocation'.translate(context),
              height: 42.rh(context),
              radius: 10,
              onPressed: () async {
                isAlreadyShowingLocationDialog = false;
                Navigator.pop(context);
                await _onTapChangeLocation();
              },
              border: BorderSide(
                color: context.color.borderColor,
              ),
              showElevation: false,
              buttonColor: context.color.primaryColor,
              textColor: context.color.tertiaryColor,
              padding: EdgeInsets.zero,
            ),
            const SizedBox(
              height: 4,
            ),
            UiUtils.buildButton(
              context,
              buttonTitle: 'continue'.translate(context),
              height: 42.rh(context),
              radius: 10,
              showElevation: false,
              onPressed: () {
                isAlreadyShowingLocationDialog = false;
                Navigator.pop(context);
              },
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }

  Widget allProperties({required BuildContext context}) {
    return BlocBuilder<HomePageInfinityScrollCubit,
        HomePageInfinityScrollState>(
      builder: (context, state) {
        if (state is HomePageInfinityScrollFailure) {
          const SizedBox.shrink();
        }
        if (state is HomePageInfinityScrollInProgress) {
          return UiUtils.buildHorizontalShimmer();
        }

        if (state is HomePageInfinityScrollSuccess) {
          if (state.properties.isEmpty) {
            return const SizedBox.shrink();
          }
          return Builder(
            builder: (context) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleHeader(
                    enableShowAll: false,
                    title: UiUtils.translate(
                      context,
                      'allProperties',
                    ),
                  ),
                  ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: sidePadding,
                    ),
                    itemCount: state.properties.length,
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      return PropertyHorizontalCard(
                        property: state.properties[index],
                      );
                    },
                  ),
                  if (context
                      .watch<HomePageInfinityScrollCubit>()
                      .isLoadingMore())
                    Center(
                      child: UiUtils.progress(
                        height: 30.rh(context),
                        width: 30.rw(context),
                      ),
                    ),
                ],
              );
            },
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget mostViewedProperties({
    required String title,
    required List<PropertyModel> mostViewedProperties,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (mostViewedProperties.isNotEmpty)
          TitleHeader(
            onSeeAll: () async {
              await _onTapMostViewedSeeAll(title: title);
            },
            title: title,
          ),
        buildMostViewedProperties(mostViewedProperties),
      ],
    );
  }

  Widget premiumProperties({
    required String title,
    required List<PropertyModel> premiumProperties,
  }) {
    return Column(
      children: [
        if (premiumProperties.isNotEmpty) ...[
          TitleHeader(
            onSeeAll: () async {
              await _onTapPremiumSeeAll(title: title);
            },
            title: title,
          ),
          buildPremiumProperties(premiumProperties),
        ],
      ],
    );
  }

  Widget buildPremiumProperties(List<PropertyModel> premiumProperties) {
    return GridView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(
        horizontal: sidePadding,
      ),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCountAndFixedHeight(
        crossAxisCount: 2,
        height: 280,
        crossAxisSpacing: 6,
      ),
      itemCount: premiumProperties.length.clamp(0, 4),
      itemBuilder: (context, index) {
        final property = premiumProperties[index];
        return BlocProvider(
          create: (context) => AddToFavoriteCubitCubit(),
          child: PropertyCardBig(
            isFromCompare: false,
            showEndPadding: false,
            isFirst: index == 0,
            onLikeChange: (type) {
              if (type == FavoriteType.add) {
                context.read<FetchFavoritesCubit>().add(property);
              } else {
                context.read<FetchFavoritesCubit>().remove(property.id);
              }
            },
            property: property,
          ),
        );
      },
    );
  }

  Widget buildMostViewedProperties(List<PropertyModel> mostViewed) {
    if (mostViewed.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 280,
      child: ListView.builder(
        itemCount: mostViewed.length.clamp(0, 4),
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(
          horizontal: sidePadding,
        ),
        physics: Constant.scrollPhysics,
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final property = mostViewed[index];
          return BlocProvider(
            create: (context) => AddToFavoriteCubitCubit(),
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 10),
              child: PropertyCardBig(
                showEndPadding: false,
                isFirst: index == 0,
                onLikeChange: (type) {
                  if (type == FavoriteType.add) {
                    context.read<FetchFavoritesCubit>().add(property);
                  } else {
                    context.read<FetchFavoritesCubit>().remove(property.id);
                  }
                },
                isFromCompare: false,
                property: property,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget categoryWidget({
    required List<Category> categories,
    required String title,
  }) {
    if (categories.isEmpty) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        TitleHeader(
          title: title,
          enableShowAll: true,
          onSeeAll: () {
            Navigator.pushNamed(context, Routes.categories);
          },
        ),
        SizedBox(
          height: 44.rh(context),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(
              horizontal: sidePadding,
            ),
            physics: Constant.scrollPhysics,
            scrollDirection: Axis.horizontal,
            itemCount: categories.length.clamp(0, Constant.maxCategoryLength),
            itemBuilder: (context, index) {
              final category = categories[index];
              Constant.propertyFilter = null;
              return buildCategoryCard(
                context: context,
                category: category,
                frontSpacing: index != 0,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget buildCategoryCard({
    required BuildContext context,
    required Category category,
    bool? frontSpacing,
  }) {
    return CategoryCard(
      frontSpacing: frontSpacing ?? false,
      onTapCategory: (category) {
        currentVisitingCategoryId = category.id;
        currentVisitingCategory = category;
        Navigator.of(context).pushNamed(
          Routes.propertiesList,
          arguments: {'catID': category.id, 'catName': category.category},
        );
      },
      category: category,
    );
  }
}
