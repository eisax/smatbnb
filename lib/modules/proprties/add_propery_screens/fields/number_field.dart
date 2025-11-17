import 'package:smatbnb/modules/proprties/add_propery_screens/custom_fields/custom_field.dart';
import 'package:smatbnb/modules/widgets/custom_text_form_field.dart';
import 'package:smatbnb/utils/Extensions/extensions.dart';
import 'package:smatbnb/utils/constant.dart';
import 'package:smatbnb/utils/extensions/lib/custom_text.dart';
import 'package:smatbnb/utils/responsiveSize.dart';
import 'package:smatbnb/utils/ui_utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:smatbnb/core/theme.dart';
import 'package:flutter/services.dart';

class CustomNumberField extends CustomField<dynamic> {
  @override
  String type = 'number';
  TextEditingController? controller;
  @override
  void init() {
    id = data['id'];
    var initialValue = '';
    if (data['value'] != null && data['value'] != 'null') {
      initialValue = "${data['value']}";
    }

    controller = TextEditingController(text: initialValue);
    super.init();
  }

  @override
  String? backValue() {
    return controller?.text;
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget render(BuildContext context) {
    return Padding(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48.rw(context),
                height: 48.rh(context),
                decoration: BoxDecoration(
                  color: context.color.tertiaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SizedBox(
                  height: 24,
                  width: 24,
                  child: FittedBox(
                    child: UiUtils.imageType(
                      data['image']?.toString() ?? '',
                      color: Constant.adaptThemeColorSvg
                          ? context.color.tertiaryColor
                          : null,
                      width: 24,
                      height: 24,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 10.rw(context),
              ),
              CustomText(
                data['name']?.toString() ?? '',
                fontWeight: FontWeight.w500,
                fontSize: context.font.large,
                color: context.color.textColorDark,
              ),
              if (data['is_required'] == 1) ...[
                const SizedBox(width: 5),
                CustomText('*', color: context.color.error),
              ],
            ],
          ),
          SizedBox(
            height: 14.rh(context),
          ),
          CustomTextFormField(
            hintText: 'addNumerical'.translate(context),
            action: TextInputAction.next,
            validator: CustomTextFieldValidator.nullCheck,
            formaters: [
              FilteringTextInputFormatter.allow(
                RegExp('[0-9]'),
              ),
            ],
            keyboard: TextInputType.number,
            controller: controller,
            onChange: (value) {
              // AbstractField.fieldsData.addAll({widget.id: value});
            },
          ),
        ],
      ),
    );
  }
}
