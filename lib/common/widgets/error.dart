import 'package:flutter/material.dart';
import 'package:dog_ration/constants/colors.dart';
import 'package:dog_ration/constants/widget_keys.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum OwnErrorType { info, error, success }

class OwnErrorWidget extends StatelessWidget {
  final String? title;
  final String? message;
  final OwnErrorType type;
  final EdgeInsets? padding;

  const OwnErrorWidget({
    super.key,
    this.title,
    this.message,
    required this.type,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
      color: errorRed,
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: Row(
          children: [
            SvgPicture.asset(
              'assets/svg/${type.name}.svg',
              width: 30,
              height: 30,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null)
                    Text(
                      title!,
                      key: WidgetKeys.errorTitle.key,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: onErrorRed,
                      ),
                    ),
                  if (message != null)
                    Text(
                      message!,
                      key: WidgetKeys.errorMessage.key,
                      style: const TextStyle(color: onErrorRed),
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
