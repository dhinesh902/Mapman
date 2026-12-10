import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/utils/constants/text_styles.dart';
import 'package:mapman/utils/extensions/string_extensions.dart';

class CustomToast {
  static show(
    BuildContext context, {
    required String title,
    bool isError = false,
  }) {
    FToast fToast = FToast();
    fToast.init(context);

    Widget toast = Container(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(35.0),
        color: isError ? GenericColors.darkRed : AppColors.primary,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isError) Icon(Icons.check, color: AppColors.whiteText, size: 18),
          SizedBox(width: 12.0),
          Flexible(
            child: Text(
              title.capitalize(),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: AppColors.whiteText,
              ),
            ),
          ),
        ],
      ),
    );

    fToast.showToast(
      child: toast,
      gravity: ToastGravity.BOTTOM,
      toastDuration: Duration(seconds: 2),
    );
  }
}

class CustomLoadingIndicator extends StatefulWidget {
  final double size;
  final Duration duration;
  final double dashWidth;
  final double dashHeight;

  const CustomLoadingIndicator({
    super.key,
    this.size = 40,
    this.duration = const Duration(milliseconds: 1200),
    this.dashWidth = 6,
    this.dashHeight = 15,
  });

  @override
  State<CustomLoadingIndicator> createState() =>
      _CustomLoadingIndicatorState();
}

class _CustomLoadingIndicatorState
    extends State<CustomLoadingIndicator>
    with SingleTickerProviderStateMixin {

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: RotationTransition(
        turns: _controller,
        child: CustomPaint(
          size: Size.square(widget.size),
          painter: _MulticolorLoaderPainter(
            dashWidth: widget.dashWidth,
            dashHeight: widget.dashHeight,
          ),
        ),
      ),
    );
  }
}

class _MulticolorLoaderPainter extends CustomPainter {
  final double dashWidth;
  final double dashHeight;

  _MulticolorLoaderPainter({
    required this.dashWidth,
    required this.dashHeight,
  });

  final Color loaderColor = AppColors.primary;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final radius = size.width * 0.36;

    for (int i = 0; i < 12; i++) {
      final angle = (2 * math.pi / 12) * i;

      final paint = Paint()
        ..color = loaderColor
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;

      canvas.save();

      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle);

      final rect = Rect.fromCenter(
        center: Offset(0, -radius),
        width: dashWidth,
        height: dashHeight,
      );

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect,
          Radius.circular(dashWidth / 2),
        ),
        paint,
      );

      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(
      covariant _MulticolorLoaderPainter oldDelegate,
      ) {
    return oldDelegate.dashWidth != dashWidth ||
        oldDelegate.dashHeight != dashHeight ||
        oldDelegate.loaderColor != loaderColor;
  }
}

class CustomErrorTextWidget extends StatelessWidget {
  const CustomErrorTextWidget({super.key, required this.title, this.color});

  final String title;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: BodyTextColors(
        title: title,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: AppColors.primary,
        textAlign: TextAlign.center,
      ),
    );
  }
}

class NoDataText extends StatelessWidget {
  const NoDataText({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: HeaderTextBlack(
        title: title,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class CustomDivider extends StatelessWidget {
  const CustomDivider({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Divider(color: GenericColors.borderGrey, height: 1),
    );
  }
}
