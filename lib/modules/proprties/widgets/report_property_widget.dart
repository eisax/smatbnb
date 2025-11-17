import 'package:smatbnb/data/cubits/Report/property_report_cubit.dart';
import 'package:smatbnb/modules/report/report_property_screen.dart';
import 'package:smatbnb/modules/widgets/blurred_dialoge_box.dart';
import 'package:smatbnb/utils/AppIcon.dart';
import 'package:smatbnb/utils/Extensions/extensions.dart';
import 'package:smatbnb/utils/extensions/lib/custom_text.dart';
import 'package:smatbnb/utils/guest_checker.dart';
import 'package:smatbnb/utils/ui_utils.dart';
import 'package:flutter/material.dart';
import 'package:smatbnb/core/theme.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

class ReportPropertyButton extends StatefulWidget {
  const ReportPropertyButton({
    required this.propertyId,
    required this.onSuccess,
    super.key,
  });
  final int propertyId;
  final Function() onSuccess;

  @override
  State<ReportPropertyButton> createState() => _ReportPropertyButtonState();
}

class _ReportPropertyButtonState extends State<ReportPropertyButton> {
  bool shouldReport = true;
  void _onTapYes(int propertyId) {
    _bottomSheet(propertyId);
  }

  void _onTapNo() {
    shouldReport = false;
    setState(() {});
  }

  void _bottomSheet(int propertyId) {
    final cubit = BlocProvider.of<PropertyReportCubit>(context);
    UiUtils.showBlurredDialoge(
      context,
      dialog: EmptyDialogBox(
        child: AlertDialog(
          backgroundColor: context.color.secondaryColor,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          content: BlocProvider.value(
            value: cubit,
            child: ReportPropertyScreen(propertyId: propertyId),
          ),
        ),
      ),
    ).then((value) {
      widget.onSuccess.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (shouldReport == false) {
      return const SizedBox.shrink();
    }
    return Container(
      height: 135,
      width: MediaQuery.of(context).size.width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark
              ? widgetsBorderColorLight.withValues(alpha: 0.1)
              : widgetsBorderColorLight,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    'didYoufindProblem'.translate(context),
                    maxLines: 2,
                    fontWeight: FontWeight.w100,
                    fontSize: context.font.large,
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      MaterialButton(
                        onPressed: () {
                          GuestChecker.check(
                            onNotGuest: () {
                              _onTapYes.call(widget.propertyId);
                            },
                          );
                        },
                        textColor: context.color.tertiaryColor,
                        shape: RoundedRectangleBorder(
                          side: BorderSide(
                            color: isDark
                                ? widgetsBorderColorLight.withValues(alpha: 0.1)
                                : widgetsBorderColorLight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: CustomText('yes'.translate(context)),
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      MaterialButton(
                        onPressed: _onTapNo,
                        textColor: context.color.tertiaryColor,
                        shape: RoundedRectangleBorder(
                          side: BorderSide(
                            color: isDark
                                ? widgetsBorderColorLight.withValues(alpha: 0.1)
                                : widgetsBorderColorLight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: CustomText('notReally'.translate(context)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SvgPicture.asset(
              Theme.of(context).brightness == Brightness.dark
                  ? AppIcons.reportDark
                  : AppIcons.report,
            ),
          ],
        ),
      ),
    );
  }
}
