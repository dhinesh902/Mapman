import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mapman/controller/offer_controller.dart';
import 'package:mapman/model/coupon_model.dart';
import 'package:mapman/routes/app_routes.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/utils/constants/enums.dart';
import 'package:mapman/utils/constants/images.dart';
import 'package:mapman/utils/constants/text_styles.dart';
import 'package:mapman/views/widgets/action_bar.dart';
import 'package:mapman/views/widgets/custom_containers.dart';
import 'package:mapman/views/widgets/custom_safearea.dart';
import 'package:mapman/views/widgets/custom_snackbar.dart';
import 'package:provider/provider.dart';

class CouponsPage extends StatefulWidget {
  const CouponsPage({super.key});

  @override
  State<CouponsPage> createState() => _CouponsPageState();
}

class _CouponsPageState extends State<CouponsPage> {
  late OfferController offerController;

  @override
  void initState() {
    super.initState();
    offerController = context.read<OfferController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      offerController.fetchAssignedCoupons();
    });
  }

  @override
  Widget build(BuildContext context) {
    offerController = context.watch<OfferController>();
    return CustomSafeArea(
      color: AppColors.scaffoldBackgroundDark,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackgroundDark,
        body: Column(
          children: [
            const ActionBar(title: 'Coupons'),
            Builder(
              builder: (context) {
                switch (offerController.couponsData.status) {
                  case Status.INITIAL:
                  case Status.LOADING:
                    return const Expanded(child: CustomLoadingIndicator());
                  case Status.COMPLETED:
                    final coupons = offerController.couponsData.data ?? [];
                    if (coupons.isEmpty) {
                      return EmptyDataContainer(
                        children: [
                          Image.asset(
                            AppIcons.discountP,
                            height: 120,
                            width: 120,
                          ),
                          const SizedBox(height: 20),
                          const BodyTextHint(
                            title: 'No Coupons Found here',
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      );
                    }
                    return Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                        physics: const BouncingScrollPhysics(),
                        itemCount: coupons.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 14,
                              childAspectRatio: 0.68,
                            ),
                        itemBuilder: (context, index) {
                          return ScratchCouponCard(
                            index: index,
                            couponData: coupons[index],
                          );
                        },
                      ),
                    );
                  case Status.ERROR:
                    return CustomErrorTextWidget(
                      title: offerController.couponsData.message ?? '',
                    );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class ScratchCouponCard extends StatelessWidget {
  final int index;
  final CouponData couponData;

  const ScratchCouponCard({
    super.key,
    required this.index,
    required this.couponData,
  });

  void _openCard(BuildContext context, bool isScratched) async {
    if (isScratched) {
      showCouponDetailsBottomSheet(
        context,
        index: index,
        couponData: couponData,
      );
    } else {
      final shouldOpenDetails = await showDialog<bool>(
        context: context,
        useSafeArea: false,
        barrierDismissible: true,
        barrierColor: AppColors.black.withValues(alpha: 0.85),
        builder: (dialogContext) {
          return ScratchCouponDialog(
            index: index,
            couponData: couponData,
            initialScratched: false,
          );
        },
      );

      if (shouldOpenDetails == true && context.mounted) {
        showCouponDetailsBottomSheet(
          context,
          index: index,
          couponData: couponData,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final offerController = context.watch<OfferController>();
    final couponId = couponData.couponId ?? couponData.id ?? index;
    final isScratched =
        offerController.isCouponScratched(couponId) ||
        couponData.scratchStatus?.toLowerCase() == 'scratched';

    return GestureDetector(
      onTap: () => _openCard(context, isScratched),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.couponElectricCyan.withValues(alpha: 0.22),
              blurRadius: 14,
              spreadRadius: 1,
            ),
          ],
        ),
        clipBehavior: Clip.hardEdge,
        child: isScratched
            ? CompactRevealedCard(couponData: couponData)
            : const CompactUnscratchedCard(),
      ),
    );
  }
}

/// Compact unscratched card for grid view using scratch.jpg
class CompactUnscratchedCard extends StatelessWidget {
  const CompactUnscratchedCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.asset(AppIcons.scratchCardP, fit: BoxFit.cover),
        ),
        Positioned(
          bottom: 10,
          left: 14,
          right: 14,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
            decoration: BoxDecoration(
              color: AppColors.darkText.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.couponGold.withValues(alpha: 0.6),
                width: 0.8,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.touch_app_rounded,
                  color: AppColors.couponGold,
                  size: 13,
                ),
                const SizedBox(width: 4),
                BodyTextColors(
                  title: 'Tap to Scratch',

                  color: AppColors.white,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact revealed card for grid view with professional voucher aesthetic

class CompactRevealedCard extends StatelessWidget {
  final CouponData couponData;

  const CompactRevealedCard({super.key, required this.couponData});

  @override
  Widget build(BuildContext context) {
    final title = couponData.title?.trim().isNotEmpty == true
        ? couponData.title!.trim()
        : '₹250 cashback';

    final amount = couponData.couponAmount ?? "";

    final description = couponData.description?.trim().isNotEmpty == true
        ? couponData.description!.trim()
        : 'Special Reward Voucher';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.couponCardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Corporate gradient header
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                height: 58,
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                  ),
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),

              // Existing brand logo
              Positioned(
                bottom: -19,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.couponGold, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black.withValues(alpha: 0.10),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(3.5),
                  child: ClipOval(
                    child: Image.asset(AppIcons.appLogoP, fit: BoxFit.contain),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          // Reward label
          BodyTextHint(
            title: 'YOU WON',
            fontSize: 10,
            fontWeight: FontWeight.w700,
          ),
          const SizedBox(height: 5),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: HeaderTextBlack(
              title: title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 14),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.couponCardBorder),
            ),
            child: Text(
              '₹$amount',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.sansita(
                color: AppColors.primary,
                fontSize: 16,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.1,
              ),
            ),
          ),

          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: BodyTextColors(
              title: description,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              color: AppColors.couponTextSubtle,
              fontSize: 10,
              fontWeight: FontWeight.w400,
            ),
          ),

          const Spacer(),

          Divider(
            height: 1,
            thickness: 1,
            indent: 12,
            endIndent: 12,
            color: AppColors.couponCardBorder,
          ),

          const SizedBox(height: 8),

          // Existing bottom instruction
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BodyTextColors(
                title: 'Tap to view details',

                color: AppColors.couponTextSubtle,
                fontSize: 9.5,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.chevron_right_rounded,
                size: 12,
                color: AppColors.couponTextSubtle,
              ),
            ],
          ),

          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// Scratch Coupon Dialog displayed inside a full page
class ScratchCouponDialog extends StatefulWidget {
  final int index;
  final CouponData couponData;
  final bool initialScratched;

  const ScratchCouponDialog({
    super.key,
    required this.index,
    required this.couponData,
    this.initialScratched = false,
  });

  @override
  State<ScratchCouponDialog> createState() => _ScratchCouponDialogState();
}

class _ScratchCouponDialogState extends State<ScratchCouponDialog> {
  late bool _isScratched;

  @override
  void initState() {
    super.initState();
    _isScratched = widget.initialScratched;
  }

  void _onScratchCompleted() {
    if (!mounted || _isScratched) return;
    setState(() {
      _isScratched = true;
    });

    HapticFeedback.heavyImpact();

    final coupon = widget.couponData;
    final couponId = coupon.couponId ?? coupon.id;
    final couponCode = coupon.couponCode?.trim() ?? '';
    if (couponId != null) {
      final offerController = context.read<OfferController>();
      offerController.markCouponScratched(couponId);
      offerController.scratchCoupon(couponId: couponId, couponCode: couponCode);
    }
  }

  void _onViewDetails() {
    final coupon = widget.couponData;
    final code = coupon.couponCode?.trim() ?? '';
    final couponId = coupon.couponId ?? coupon.id ?? widget.index;

    final offerController = context.read<OfferController>();
    offerController.markCouponScratched(couponId);

    if (code.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: code));
      offerController.setCopiedCoupon(
        couponId: coupon.couponId ?? coupon.id,
        couponCode: code,
      );
    }

    CustomToast.show(
      context,
      title: 'Congratulations! Code copied to clipboard',
    );

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final coupon = widget.couponData;

    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: AppColors.transparent,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.couponDarkNavy,
              AppColors.couponDialogBgStart,
              AppColors.couponDarkNavy,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  physics: NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Title & Subtitle
                      BodyTextColors(
                        title: _isScratched
                            ? 'You Unlocked Cashback!'
                            : 'Scratch & Win!',
                        textAlign: TextAlign.center,
                        color: AppColors.whiteText,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.maxFinite,
                        height: MediaQuery.of(context).size.height / 1.22,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: AppColors.white.withValues(alpha: 0.16),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.35),
                              blurRadius: 26,
                              spreadRadius: 2,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.hardEdge,
                        child: InteractiveScratchCard(
                          couponData: coupon,
                          isInitiallyScratched: _isScratched,
                          onCompleted: _onScratchCompleted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_isScratched) ...[
                Positioned(
                  bottom: 100,
                  left: 50,
                  right: 50,
                  child: SizedBox(
                    width: 270,
                    height: 50,
                    child: Material(
                      color: AppColors.transparent,
                      child: InkWell(
                        onTap: _onViewDetails,
                        borderRadius: BorderRadius.circular(10),
                        splashColor: AppColors.white.withValues(alpha: 0.25),
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                AppColors.couponOrangeStart,
                                AppColors.couponOrangeEnd,
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.couponOrangeEnd.withValues(
                                  alpha: 0.45,
                                ),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              BodyTextColors(
                                title: 'View Details',
                                color: AppColors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: AppColors.white.withValues(
                                    alpha: 0.25,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: AppColors.white,
                                  size: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Helper method to display bottom sheet inside scratch card details
void showCouponDetailsBottomSheet(
  BuildContext context, {
  required int index,
  required CouponData couponData,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    enableDrag: false,
    useRootNavigator: true,
    isDismissible: true,
    backgroundColor: AppColors.transparent,
    barrierColor: AppColors.black.withValues(alpha: 0.85),
    builder: (bottomSheetContext) {
      return CouponDetailsBottomSheet(index: index, couponData: couponData);
    },
  );
}

/// Bottom Sheet displaying Scratch Card Details, claim button & terms
class CouponDetailsBottomSheet extends StatelessWidget {
  final int index;
  final CouponData couponData;

  const CouponDetailsBottomSheet({
    super.key,
    required this.index,
    required this.couponData,
  });

  void _onClaimCashback(BuildContext context) {
    final code = couponData.couponCode?.trim() ?? '';
    final couponId = couponData.couponId ?? couponData.id ?? index;

    final offerController = context.read<OfferController>();
    offerController.markCouponScratched(couponId);

    if (code.isNotEmpty) {
      Clipboard.setData(ClipboardData(text: code));
      offerController.setCopiedCoupon(
        couponId: couponData.couponId ?? couponData.id,
        couponCode: code,
      );
      CustomToast.show(context, title: 'Coupon code $code ready to apply!');
    }

    Navigator.of(context).pop(true);
    context.pushNamed(AppRoutes.wallets);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Stack(
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.92,
          ),
          padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.couponDarkNavy, AppColors.couponDialogBgStart],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Bottom sheet drag handle
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 14),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4.5,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.celebration_rounded,
                        size: 13,
                        color: AppColors.couponAmber,
                      ),
                      const SizedBox(width: 5),
                      BodyTextColors(
                        title: 'REWARD READY',
                        color: AppColors.couponAmber,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Top Title & Subtitle
                BodyTextColors(
                  title: 'Congratulations!',
                  textAlign: TextAlign.center,
                  color: AppColors.whiteText,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
                const SizedBox(height: 18),

                // The Card with elevated shadow and crisp border
                Center(
                  child: Container(
                    width: 270,
                    height: 400,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: AppColors.white.withValues(alpha: 0.16),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.35),
                          blurRadius: 26,
                          spreadRadius: 2,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: FullRevealedCard(couponData: couponData),
                  ),
                ),
                const SizedBox(height: 16),

                // Claim cashback button
                Material(
                  color: AppColors.transparent,
                  child: InkWell(
                    onTap: () => _onClaimCashback(context),
                    borderRadius: BorderRadius.circular(10),
                    splashColor: AppColors.white.withValues(alpha: 0.25),
                    child: Container(
                      width: double.infinity,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            AppColors.couponOrangeStart,
                            AppColors.couponOrangeEnd,
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.couponOrangeEnd.withValues(
                              alpha: 0.45,
                            ),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.account_balance_wallet_rounded,
                            color: AppColors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 9),
                          BodyTextColors(
                            title: 'Claim Cashback',
                            color: AppColors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Divider(
                  color: AppColors.white.withValues(alpha: 0.12),
                  height: 1,
                  thickness: 1,
                ),
                const SizedBox(height: 12),

                // Terms & Conditions section
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 14,
                            color: AppColors.white.withValues(alpha: 0.75),
                          ),
                          const SizedBox(width: 6),
                          BodyTextColors(
                            title: 'Terms & Conditions',
                            color: AppColors.white,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildBullet(
                        'Cashback is credited to your wallet within 24 hours.',
                      ),
                      _buildBullet('Valid for 7 days from the date of reveal.'),
                      _buildBullet(
                        'One scratch card per transaction. Non-transferable.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Close button at top right
        Positioned(
          top: 14,
          right: 14,
          child: InkWell(
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.white.withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.white.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.close_rounded,
                color: AppColors.white.withValues(alpha: 0.85),
                size: 18,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 5.5, right: 8),
            width: 4,
            height: 4,
            decoration: const BoxDecoration(
              color: AppColors.couponHintGrey,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: BodyTextColors(
              title: text,
              color: AppColors.couponHintGrey,
              fontSize: 11.5,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated Amount widget using a zoom out into zoom in Tween animation
class ZoomAmountText extends StatelessWidget {
  final num amount;
  final TextStyle style;
  final Duration duration;

  const ZoomAmountText({
    super.key,
    required this.amount,
    required this.style,
    this.duration = const Duration(seconds: 4),
  });

  @override
  Widget build(BuildContext context) {
    final displayVal = amount.toInt();

    return TweenAnimationBuilder<double>(
      key: ValueKey(amount),
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: duration,
      curve: Curves.easeInOutCubic,
      builder: (context, t, child) {
        // Zoom in and zoom out animation with clamped parametric values
        double scale;
        if (t <= 0.4) {
          final p = (t / 0.4).clamp(0.0, 1.0);
          scale = Curves.easeOut.transform(p) * 1.25;
        } else if (t <= 0.7) {
          final p = ((t - 0.4) / 0.3).clamp(0.0, 1.0);
          scale = 1.25 - Curves.easeInOut.transform(p) * 0.40;
        } else {
          final p = ((t - 0.7) / 0.3).clamp(0.0, 1.0);
          scale = 0.85 + Curves.easeOutBack.transform(p) * 0.15;
        }

        if (scale <= 0.0) return const SizedBox.shrink();

        return Transform.scale(
          scale: scale.clamp(0.0, 1.4),
          child: Text(
            '₹$displayVal',
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        );
      },
    );
  }
}

/// Full Revealed Card corresponding to Image 2
class FullRevealedCard extends StatelessWidget {
  final CouponData couponData;

  const FullRevealedCard({super.key, required this.couponData});

  @override
  Widget build(BuildContext context) {
    final title = couponData.title?.trim().isNotEmpty == true
        ? couponData.title!.trim()
        : '₹250 cashback';
    final code = couponData.couponCode?.trim().isNotEmpty == true
        ? couponData.couponCode!.trim()
        : 'CASH250';
    final description = couponData.description?.trim().isNotEmpty == true
        ? couponData.description!.trim()
        : 'Apply this code at checkout';

    return Container(
      color: AppColors.white,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            children: [
              // Cyan top header
              Container(
                height: 105,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.couponCyanStart,
                      AppColors.couponCyanEnd,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),

              const SizedBox(height: 44),

              // "You won"
              BodyTextColors(
                title: 'You won',
                color: AppColors.couponTextDark,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              const SizedBox(height: 6),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: HeaderTextBlack(
                  title: title,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 10),
              ZoomAmountText(
                amount:
                    double.tryParse(
                      couponData.couponAmount?.toString() ?? '0',
                    ) ??
                    0.0,
                style: GoogleFonts.sansita(
                  fontSize: 24,
                  color: AppColors.couponCyanEnd,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              // Dashed Coupon Code Box
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: CustomPaint(
                  painter: DashedRectPainter(
                    color: AppColors.couponCodeBorder,
                    radius: 12,
                    strokeWidth: 1.4,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.couponCodeBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: BodyTextColors(
                            title: code,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,

                            color: AppColors.couponTextSlate,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                        InkWell(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: code));
                            context.read<OfferController>().setCopiedCoupon(
                              couponId: couponData.couponId ?? couponData.id,
                              couponCode: code,
                            );
                            CustomToast.show(
                              context,
                              title: 'Coupon code $code copied!',
                            );
                          },
                          child: const Icon(
                            Icons.copy_rounded,
                            size: 19,
                            color: AppColors.couponTextMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Subtitle
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: BodyTextColors(
                  title: description,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,

                  color: AppColors.couponTextMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),

              const SizedBox(height: 22),
            ],
          ),

          // Brand Logo Avatar
          Positioned(
            top: 72,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black.withValues(alpha: 0.14),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(5),
                child: ClipOval(
                  child: Image.asset(AppIcons.appLogoP, fit: BoxFit.contain),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interactive scratch card layer using scratch.jpg with smooth drag scratching
/// Interactive scratch card restricted to bottom-center grey box on scratch.jpg
class InteractiveScratchCard extends StatefulWidget {
  final CouponData couponData;
  final bool isInitiallyScratched;
  final VoidCallback onCompleted;

  const InteractiveScratchCard({
    super.key,
    required this.couponData,
    required this.isInitiallyScratched,
    required this.onCompleted,
  });

  @override
  State<InteractiveScratchCard> createState() => _InteractiveScratchCardState();
}

class _InteractiveScratchCardState extends State<InteractiveScratchCard> {
  final List<Offset?> _points = [];
  final Set<int> _scratchedCells = {};
  late bool _isComplete;
  ui.Image? _scratchImage;

  @override
  void initState() {
    super.initState();
    _isComplete = widget.isInitiallyScratched;
    _loadScratchImage();
  }

  @override
  void didUpdateWidget(covariant InteractiveScratchCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isInitiallyScratched != oldWidget.isInitiallyScratched) {
      _isComplete = widget.isInitiallyScratched;
    }
  }

  Future<void> _loadScratchImage() async {
    try {
      final ByteData data = await rootBundle.load(AppIcons.scratchCardP);
      final Uint8List bytes = data.buffer.asUint8List();
      final ui.Codec codec = await ui.instantiateImageCodec(bytes);
      final ui.FrameInfo frame = await codec.getNextFrame();
      if (mounted) {
        setState(() {
          _scratchImage = frame.image;
        });
      }
    } catch (e) {
      debugPrint('Failed to load scratch card image: $e');
    }
  }

  Rect _getBoxRect(Size size) {
    // Relative coordinates of grey-shaded box on 900x1600 scratch.jpg
    const double kLeftRatio = 60.0 / 900.0;
    const double kRightRatio = 830.0 / 900.0;
    const double kTopRatio = 800.0 / 1600.0;
    const double kBottomRatio = 1180.0 / 1600.0;

    return Rect.fromLTRB(
      size.width * kLeftRatio,
      size.height * kTopRatio,
      size.width * kRightRatio,
      size.height * kBottomRatio,
    );
  }

  static const int _cols = 16;
  static const int _rows = 12;

  void _markCell(Offset point, Rect boxRect) {
    if (!boxRect.contains(point)) return;
    final relX = ((point.dx - boxRect.left) / boxRect.width).clamp(0.0, 1.0);
    final relY = ((point.dy - boxRect.top) / boxRect.height).clamp(0.0, 1.0);
    final cellX = (relX * (_cols - 1)).round();
    final cellY = (relY * (_rows - 1)).round();
    _scratchedCells.add(cellY * _cols + cellX);
  }

  void _recordPoint(Offset point, Rect boxRect) {
    if (_isComplete) return;

    if (_points.isNotEmpty && _points.last != null) {
      final prev = _points.last!;
      final distance = (point - prev).distance;
      if (distance > 4.0) {
        final steps = (distance / 4.0).ceil();
        for (int i = 1; i < steps; i++) {
          final interp = Offset.lerp(prev, point, i / steps)!;
          _markCell(interp, boxRect);
        }
      }
    }
    _points.add(point);
    _markCell(point, boxRect);

    // Require scratching the full grey space (~78% coverage) to complete
    final progress = _scratchedCells.length / (_cols * _rows);
    if (progress >= 0.78) {
      _isComplete = true;
      widget.onCompleted();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final targetAmount =
        double.tryParse(widget.couponData.couponAmount?.toString() ?? '0') ??
        0.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final boxRect = _getBoxRect(size);
        final borderRadius = size.width * 0.045;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (details) {
            if (_isComplete) return;
            if (boxRect.contains(details.localPosition)) {
              _recordPoint(details.localPosition, boxRect);
            }
          },
          onPanUpdate: (details) {
            if (_isComplete) return;
            if (boxRect.contains(details.localPosition)) {
              _recordPoint(details.localPosition, boxRect);
            } else {
              if (_points.isNotEmpty && _points.last != null) {
                _points.add(null);
                setState(() {});
              }
            }
          },
          onPanEnd: (_) {
            if (_points.isNotEmpty && _points.last != null) {
              _points.add(null);
              setState(() {});
            }
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Positioned(
                  left: boxRect.left,
                  top: boxRect.top,
                  width: boxRect.width,
                  height: boxRect.height,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(borderRadius),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.whiteText,
                        image: DecorationImage(
                          image: AssetImage(
                            targetAmount > 100
                                ? AppIcons.mapmanBg
                                : AppIcons.mapmanBg1,
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: (_isComplete || widget.isInitiallyScratched)
                                ? ZoomAmountText(
                                    amount: targetAmount,
                                    duration: const Duration(seconds: 4),
                                    style: GoogleFonts.blackOpsOne(
                                      fontSize: 40,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                RepaintBoundary(
                  child: CustomPaint(
                    painter: ScratchMaskPainter(
                      scratchImage: _scratchImage,
                      points: _points,
                      brushRadius: 18.0,
                      boxRect: boxRect,
                      borderRadius: borderRadius,
                      isComplete: _isComplete,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Custom painter erasing parts of scratch.jpg ONLY inside the grey-shaded area
class ScratchMaskPainter extends CustomPainter {
  final ui.Image? scratchImage;
  final List<Offset?> points;
  final double brushRadius;
  final Rect boxRect;
  final double borderRadius;
  final bool isComplete;

  ScratchMaskPainter({
    required this.scratchImage,
    required this.points,
    required this.brushRadius,
    required this.boxRect,
    required this.borderRadius,
    required this.isComplete,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.saveLayer(Rect.fromLTWH(0, 0, size.width, size.height), Paint());

    // 1. Draw scratch.jpg as the entire card cover
    if (scratchImage != null) {
      final srcRect = Rect.fromLTWH(
        0,
        0,
        scratchImage!.width.toDouble(),
        scratchImage!.height.toDouble(),
      );
      final dstRect = Rect.fromLTWH(0, 0, size.width, size.height);
      canvas.drawImageRect(
        scratchImage!,
        srcRect,
        dstRect,
        Paint()..filterQuality = FilterQuality.medium,
      );
    } else {
      // Fallback background while asset is decoding
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size.width, size.height),
        Paint()..color = AppColors.couponTextSlate,
      );
    }

    // 2. Erase scratch stroke path restricted strictly to boxRect
    final rrect = RRect.fromRectAndRadius(
      boxRect,
      Radius.circular(borderRadius),
    );
    if (isComplete) {
      canvas.drawRRect(rrect, Paint()..blendMode = BlendMode.clear);
    } else {
      canvas.save();
      canvas.clipRRect(rrect);

      final erasePaint = Paint()
        ..blendMode = BlendMode.clear
        ..strokeWidth = brushRadius * 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;

      for (int i = 0; i < points.length - 1; i++) {
        if (points[i] != null && points[i + 1] != null) {
          canvas.drawLine(points[i]!, points[i + 1]!, erasePaint);
        } else if (points[i] != null && points[i + 1] == null) {
          canvas.drawCircle(
            points[i]!,
            brushRadius,
            Paint()..blendMode = BlendMode.clear,
          );
        }
      }

      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(ScratchMaskPainter oldDelegate) => true;
}

/// Dashed border painter for the coupon code container
class DashedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;
  final double dash;
  final double radius;

  DashedRectPainter({
    this.color = AppColors.couponCodeBorder,
    this.strokeWidth = 1.2,
    this.dash = 5.0,
    this.gap = 3.5,
    this.radius = 12.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(radius),
        ),
      );

    final dashPath = Path();
    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final length = math.min(dash, metric.length - distance);
        dashPath.addPath(
          metric.extractPath(distance, distance + length),
          Offset.zero,
        );
        distance += dash + gap;
      }
    }

    canvas.drawPath(dashPath, paint);
  }

  @override
  bool shouldRepaint(DashedRectPainter oldDelegate) =>
      color != oldDelegate.color || strokeWidth != oldDelegate.strokeWidth;
}
