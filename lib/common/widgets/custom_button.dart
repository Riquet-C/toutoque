import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../constants/app_sizes.dart';
import '../../constants/colors.dart';

enum ButtonSize { small, large }

enum ButtonBackground { plain, bordered, transparent }

enum ButtonType { basic, danger, white }

class CustomButton extends StatelessWidget {
  final String? text;
  final Function? onTap;
  final ButtonBackground background;
  final ButtonType type;
  final ButtonSize size;
  final Function? onDisabledTap;
  final bool? loading;
  final Widget? child;
  final Widget? icon;
  final bool? disabled;
  final TextStyle? textStyle;

  const CustomButton(
    this.text, {
    super.key,
    required this.onTap,
    this.background = ButtonBackground.plain,
    this.size = ButtonSize.small,
    this.type = ButtonType.basic,
    this.onDisabledTap,
    this.loading,
    this.child,
    this.icon,
    this.disabled,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final isLoading = loading != null && loading == true;
    final isDisabled = disabled != null && disabled == true;
    final bool isSmallButton = size == ButtonSize.small;
    final bool haveBackGroundColor = background == ButtonBackground.plain;
    final bool isTransparentButton = background == ButtonBackground.transparent;
    final bool isDefaultBackGround = type == ButtonType.basic;
    final bool isWhiteButton = type == ButtonType.white;
    final palette = context.palette;

    // Prevents ripple effect
    final effectColor = isDisabled
        ? Colors.transparent
        : palette.onGround.withAlpha(20);

    return Material(
      borderRadius: BorderRadius.circular(kDefaultRadius),
      color: Colors.transparent,
      child: Container(
        constraints: BoxConstraints(
          minWidth: isSmallButton ? 104 : 176,
          minHeight: 36,
        ),
        child: Ink(
          decoration: BoxDecoration(
            color: isDisabled
                ? (palette.raised.withValues(alpha: .4))
                : haveBackGroundColor
                ? isDefaultBackGround
                      ? palette.accent
                      : isWhiteButton
                      ? palette.raised
                      : errorRed
                : isTransparentButton
                ? Colors.transparent
                : palette.raised,
            border: haveBackGroundColor || isTransparentButton
                ? null
                : Border.all(color: palette.accent, width: 1.5),
            borderRadius: BorderRadius.circular(kDefaultRadius + 2),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(kDefaultRadius - 2),
            splashColor:
                effectColor, // FIXME use picked color but keep disabled effect
            highlightColor: effectColor,
            onTap: isDisabled
                ? (onDisabledTap != null ? () => onDisabledTap!() : null)
                : () => !isLoading
                      ? (onTap != null ? onTap!() : () {})
                      : kDebugMode
                      // ignore: avoid_print
                      ? print('Ignored because tapped during loading')
                      : () => {},
            child: IntrinsicWidth(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: kDefaultPadding,
                  vertical: kDefaultTinyPadding,
                ),
                child: Stack(
                  alignment: AlignmentDirectional.center,
                  children: [
                    Opacity(
                      opacity: loading == true ? 0 : 1,
                      child: text != null
                          ? _text(
                              context,
                              icon,
                              isDisabled: isDisabled,
                              textStyle: textStyle,
                            )
                          : child!,
                    ),
                    if (loading == true)
                      Positioned.fill(
                        child: _loading(palette, isDisabled: isDisabled),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _ink(AppPalette palette, {required bool isDisabled}) {
    final hasPlainBackground = background == ButtonBackground.plain;
    final isPlainOrTransparent =
        hasPlainBackground || background == ButtonBackground.transparent;

    if (isDisabled) return palette.onGround;
    if (type == ButtonType.white && isPlainOrTransparent) {
      return palette.onGround;
    }
    if (!hasPlainBackground) return palette.accent;
    return type == ButtonType.danger ? onErrorRed : palette.onAccent;
  }

  Widget _loading(AppPalette palette, {required bool isDisabled}) => Center(
    child: SizedBox(
      child: AspectRatio(
        aspectRatio: 1,
        child: CircularProgressIndicator(
          color: _ink(palette, isDisabled: isDisabled),
          strokeWidth: 2,
        ),
      ),
    ),
  );

  Widget _text(
    BuildContext context,
    Widget? icon, {
    required bool isDisabled,
    TextStyle? textStyle,
  }) {
    final textWidget = Text(
      softWrap: true,
      text!,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: _ink(context.palette, isDisabled: isDisabled),
      ),
    );

    return icon == null
        ? textWidget
        : Row(
            spacing: kDefaultTinyPadding,
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              icon,
              if (text != '') ...[
                const SizedBox(width: kDefaultTinyPadding),
                textWidget,
              ],
            ],
          );
  }
}
