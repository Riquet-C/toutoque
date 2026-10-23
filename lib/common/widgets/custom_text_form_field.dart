import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/svg.dart';

import '../../constants/app_sizes.dart';
import '../../constants/colors.dart';

class CustomTextFormField extends HookWidget {
  final String? label;
  final String? hintText;
  final String? prefixIcon;
  final Widget? suffixIcon;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool autocorrect;
  final bool togglable;
  final bool enableSuggestions;
  final bool? clearable;
  final bool? autofocus;
  final bool? obscureText;
  final bool hideBorder;
  final TextInputAction? textInputAction;
  final Function? onEditingComplete;
  final String? error;
  final bool? readOnly;
  final FormFieldValidator<String>? validator;
  final GestureTapCallback? onTap;
  final AutovalidateMode? autovalidateMode;
  final EdgeInsets? contentPadding;
  final Color? background;
  final int? minLines;
  final int? maxLines;
  final bool? enableContextMenu;
  final bool enabled;

  const CustomTextFormField({
    super.key,
    this.label,
    this.prefixIcon,
    this.suffixIcon,
    required this.controller,
    this.hintText,
    this.keyboardType,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.hideBorder = false,
    this.togglable = false,
    this.textInputAction,
    this.onEditingComplete,
    this.error,
    this.autofocus,
    this.clearable,
    this.readOnly,
    this.onTap,
    this.validator,
    this.autovalidateMode,
    this.obscureText,
    this.inputFormatters,
    this.contentPadding,
    this.background,
    this.minLines = 1,
    this.maxLines,
    this.enableContextMenu = true,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final textClearable = useState(false);
    final passwordVisible = useState(false);

    useEffect(() {
      listener() {
        textClearable.value = controller!.text.isNotEmpty;
      }

      controller?.addListener(listener);

      // run this callback on widget disposal
      return () {
        controller?.removeListener(listener);
      };
    }, [true]);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          style: TextStyle(color: context.palette.onGround),
          enabled: enabled,
          minLines: minLines,
          maxLines: maxLines ?? minLines,
          controller: controller,
          keyboardType: keyboardType,
          autocorrect: autocorrect,
          enableSuggestions: enableSuggestions,
          textInputAction: textInputAction,
          autofocus: autofocus ?? false,
          readOnly: readOnly ?? false,
          validator: validator,
          autovalidateMode: autovalidateMode,
          contextMenuBuilder: (context, editableTextState) {
            return const SizedBox.shrink();
          },
          onTap: onTap,
          obscureText:
              (togglable ? !passwordVisible.value : obscureText) ?? false,
          inputFormatters: inputFormatters ?? [],
          onEditingComplete: () =>
              onEditingComplete != null ? onEditingComplete!() : '',
          decoration: InputDecoration(
            labelText: label,
            labelStyle: Theme.of(context).textTheme.labelLarge,
            prefixIcon: Padding(
              padding: const EdgeInsets.only(
                left: kDefaultSmallPadding,
                right: kDefaultTinyPadding,
              ),
              child: SvgPicture.asset(
                prefixIcon ?? "assets/icons/search.svg",
                colorFilter: ColorFilter.mode(
                  enabled
                      ? context.palette.onGround
                      : context.palette.onGroundTertiary,
                  BlendMode.srcIn,
                ),
              ),
            ),
            hintStyle: Theme.of(context).textTheme.labelLarge!.copyWith(
              color: enabled
                  ? context.palette.onGround
                  : context.palette.onGroundTertiary,
            ),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: context.palette.onGround,
                width: 1.0,
              ),
              borderRadius: BorderRadius.circular(8.0),
            ),
            disabledBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: context.palette.onGroundTertiary,
                width: 1.0,
              ),
              borderRadius: BorderRadius.circular(8.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(
                color: context.palette.onGround,
                width: 1.0,
              ),
              borderRadius: BorderRadius.circular(8.0),
            ),
            errorBorder: OutlineInputBorder(
              borderSide: BorderSide(color: errorRed, width: 1.0),
              borderRadius: BorderRadius.circular(8.0),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderSide: BorderSide(color: errorRed, width: 1.0),
              borderRadius: BorderRadius.circular(8.0),
            ),
            hintText: hintText ?? label,
            focusColor: background,
            fillColor: background,
            hoverColor: background,
            contentPadding:
                contentPadding ??
                const EdgeInsets.symmetric(horizontal: Sizes.p8, vertical: 12),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  error!,
                  style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                    color: context.palette.accent,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
