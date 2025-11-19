// ignore_for_file: must_be_immutable
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:smatbnb/core/theme.dart';
import 'package:smatbnb/exports/main_export.dart';

/// Legacy subscription payment screen. Not used in Ecocash-only flow.
/// Left as a simple placeholder so old routes (if any) do not crash.
class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  static Route<dynamic> route(RouteSettings settings) {
    return CupertinoPageRoute(
      builder: (context) => const SubscriptionScreen(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.color.primaryColor,
      appBar: UiUtils.buildAppBar(
        context,
        showBackButton: true,
        title: UiUtils.translate(context, 'subscriptionPlan'),
      ),
      body: Center(
        child: CustomText(
          UiUtils.translate(context, 'thisScreenIsNotInUse'),
        ),
      ),
    );
  }
}
