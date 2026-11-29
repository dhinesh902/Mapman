import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mapman/controller/offer_controller.dart';
import 'package:mapman/model/offers_model.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/utils/constants/enums.dart';
import 'package:mapman/utils/constants/text_styles.dart';
import 'package:mapman/views/widgets/action_bar.dart';
import 'package:mapman/views/widgets/custom_buttons.dart';
import 'package:mapman/views/widgets/custom_snackbar.dart';
import 'package:provider/provider.dart';

class ViewCoupons extends StatefulWidget {
  const ViewCoupons({super.key, this.shopId, this.amount});

  final int? shopId;
  final num? amount;

  @override
  State<ViewCoupons> createState() => _ViewCouponsState();
}

class _ViewCouponsState extends State<ViewCoupons> {
  final TextEditingController _promoController = TextEditingController();

  String? _appliedPromo;
  String? _applyingCode;

  num get currentAmount => widget.amount ?? 1000;

  @override
  void initState() {
    super.initState();
    final offerController = context.read<OfferController>();
    final applied = offerController.applyOfferCouponData.data;
    if (applied != null && applied.applyType == 'apply') {
      // Retain already applied code if present
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      offerController.fetchAllOffers();
      if (widget.shopId != null && widget.shopId != 0) {
        offerController.getShopOffers(shopId: widget.shopId!);
      }
    });
  }

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  Future<void> _applyOfferCoupon(String code) async {
    setState(() {
      _applyingCode = code;
    });
    try {
      final offerController = context.read<OfferController>();
      final res = await offerController.applyOfferCoupon(
        amount: currentAmount,
        offerCouponCode: code,
        applyType: 'apply',
      );

      if (!mounted) return;

      if (res.status == Status.COMPLETED && res.data != null) {
        setState(() {
          _appliedPromo = code;
          _promoController.text = code;
        });
        CustomToast.show(
          context,
          title:
              'Coupon applied! You saved ₹${res.data?.couponDiscountAmount?.toStringAsFixed(0) ?? '0'}',
        );
        Future.delayed(const Duration(milliseconds: 300), () {
          if (mounted) {
            Navigator.of(context).pop(code);
          }
        });
      } else {
        CustomToast.show(context, title: res.message ?? '', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _applyingCode = null;
        });
      }
    }
  }

  Future<void> _removeOfferCoupon(String code) async {
    final offerController = context.read<OfferController>();
    await offerController.applyOfferCoupon(
      amount: currentAmount,
      offerCouponCode: code,
      applyType: 'notApply',
    );
    offerController.clearApplyOfferCoupon();
    if (!mounted) return;
    setState(() {
      _appliedPromo = null;
      _promoController.clear();
    });
    CustomToast.show(context, title: 'Coupon removed');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackgroundDark,
      appBar: ActionBar(title: 'Available Coupons'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 55,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Row(
                  children: [
                    const SizedBox(width: 9),
                    const Icon(
                      Icons.sell_outlined,
                      color: AppColors.darkGrey,
                      size: 18,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _promoController,
                        textCapitalization: TextCapitalization.characters,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'ENTER PROMO CODE',
                          hintStyle: TextStyle(
                            fontSize: 11,
                            color: AppColors.lightGreyHint,
                            letterSpacing: 0.4,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 100,
                      height: double.infinity,
                      child: CustomFullButton(
                        isDialogue: true,
                        title: 'APPLY',
                        child:
                            (_applyingCode != null &&
                                _applyingCode == _promoController.text.trim())
                            ? const Center(
                                child: SizedBox(
                                  height: 18,
                                  width: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            : null,
                        onTap: () {
                          if (_promoController.text.isEmpty) {
                            CustomToast.show(
                              context,
                              title: "Please enter promo code",
                              isError: true,
                            );
                            return;
                          }
                          if (_applyingCode != null) return;
                          final text = _promoController.text.trim();
                          if (text.isNotEmpty) {
                            _applyOfferCoupon(text);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppColors.whiteText,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: GenericColors.darkGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 9),
                    const HeaderTextBlack(
                      title: 'Your cart amount',
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                    const Spacer(),
                    HeaderTextBlack(
                      title: '₹${currentAmount.toStringAsFixed(0)}',
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              Consumer<OfferController>(
                builder: (context, controller, _) {
                  final count = controller.allOffersData.data?.length ?? 0;
                  return Row(
                    children: [
                      const HeaderTextBlack(
                        title: 'Available for you',
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: .07),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: BodyTextColors(
                          title: '$count ${count == 1 ? 'offer' : 'offers'}',
                          fontSize: 10,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 14),

              Consumer<OfferController>(
                builder: (context, controller, _) {
                  switch (controller.allOffersData.status) {
                    case Status.INITIAL:
                    case Status.LOADING:
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: CustomLoadingIndicator(),
                      );
                    case Status.COMPLETED:
                      final offersData = controller.allOffersData.data ?? [];
                      if (offersData.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: NoDataText(title: 'No offers available'),
                        );
                      }
                      return Column(
                        children: List.generate(offersData.length, (index) {
                          final promo = PromoOffer.fromOffersData(
                            offersData[index],
                            index,
                          );
                          final isThisApplying = _applyingCode == promo.code;
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 15),
                            child: PromoOfferCard(
                              offer: promo,
                              isApplied: _appliedPromo == promo.code,
                              isApplying: isThisApplying,
                              onApply: () {
                                if (_applyingCode != null) return;
                                if (_appliedPromo == promo.code) {
                                  _removeOfferCoupon(promo.code);
                                } else {
                                  _applyOfferCoupon(promo.code);
                                }
                              },
                            ),
                          );
                        }),
                      );
                    case Status.ERROR:
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 30),
                        child: CustomErrorTextWidget(
                          title:
                              controller.allOffersData.message ??
                              'Failed to load offers',
                        ),
                      );
                  }
                },
              ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class PromoOffer {
  final String code;
  final String discount;
  final String discountLabel;
  final String title;
  final String description;
  final Color color;
  final Color secondaryColor;
  final bool isBestOffer;
  final bool isLocked;
  final int? unlockAmount;
  final bool? offerCouponApplied;

  const PromoOffer({
    required this.code,
    required this.discount,
    required this.discountLabel,
    required this.title,
    required this.description,
    required this.color,
    required this.secondaryColor,
    this.offerCouponApplied = false,
    this.isBestOffer = false,
    this.isLocked = false,
    this.unlockAmount,
  });

  factory PromoOffer.fromOffersData(OffersData data, int index) {
    const gradients = [
      [Color(0xFF2859E8), Color(0xFF4538CF)],
      [Color(0xFF873BE9), Color(0xFF6920B8)],
      [Color(0xFF079B76), Color(0xFF007D69)],
      [Color(0xFFFA709A), Color(0xFFFEE140)],
      [Color(0xFFFF512F), Color(0xFFDD2476)],
      [Color(0xFF00C6FF), Color(0xFF0072FF)],
      [Color(0xFF8E2DE2), Color(0xFF4A00E0)],
      [Color(0xFFFC5C7D), Color(0xFF6A82FB)],
      [Color(0xFF11998E), Color(0xFF38EF7D)],
      [Color(0xFFFF8008), Color(0xFFFFC837)],
    ];
    final colors = gradients[index % gradients.length];

    final rawPercentage = data.offerPercentage?.trim() ?? '0';
    final discountStr =
        (rawPercentage.contains('%') || rawPercentage.startsWith('₹'))
        ? rawPercentage
        : '$rawPercentage%';

    final desc = (data.offerDetails != null && data.offerDetails!.isNotEmpty)
        ? data.offerDetails!.join(' · ')
        : (data.offerExpiry != null && data.offerExpiry!.trim().isNotEmpty
              ? 'Valid till ${data.offerExpiry}'
              : 'Special discount offer');

    final code =
        (data.offerCouponCode != null && data.offerCouponCode!.isNotEmpty)
        ? data.offerCouponCode!
        : 'OFFER${data.id ?? (index + 1)}';

    return PromoOffer(
      code: code,
      discount: discountStr,
      discountLabel: 'OFF',
      title: data.offerTitle ?? 'Special Offer',
      description: desc,
      color: colors[0],
      secondaryColor: colors[1],
      isBestOffer: index == 0,
      isLocked: false,
      offerCouponApplied: data.offerCouponApplied ?? false,
    );
  }
}

class PromoOfferCard extends StatelessWidget {
  final PromoOffer offer;
  final bool isApplied;
  final bool isApplying;
  final VoidCallback onApply;

  const PromoOfferCard({
    super.key,
    required this.offer,
    required this.onApply,
    this.isApplied = false,
    this.isApplying = false,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = offer.offerCouponApplied == true;

    return LayoutBuilder(
      builder: (context, constraints) {
        final leftWidth = constraints.maxWidth * 0.34;
        return Opacity(
          opacity: isDisabled ? 0.6 : 1.0,
          child: Container(
            height: 150,
            decoration: BoxDecoration(
              color: (offer.isLocked || isDisabled)
                  ? const Color(0xFFF8FAFC)
                  : Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: isDisabled
                    ? const Color(0xFFCBD5E1)
                    : const Color(0xFFE5EAF1),
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: Row(
                children: [
                  SizedBox(
                    width: leftWidth,
                    child: _buildDiscountSection(isDisabled: isDisabled),
                  ),
                  Expanded(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 11, 11, 10),
                          child: _BuildOfferDetails(
                            offer: offer,
                            onApply: onApply,
                            isApplied: isApplied,
                            isApplying: isApplying,
                            isDisabled: isDisabled,
                          ),
                        ),

                        Positioned(left: -8, top: -8, child: _ticketCutout()),
                        Positioned(
                          left: -8,
                          bottom: -8,
                          child: _ticketCutout(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _ticketCutout() {
    return Container(
      width: 16,
      height: 16,
      decoration: BoxDecoration(
        color: const Color(0xFFF5F6F8),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE5EAF1), width: 0.5),
      ),
    );
  }

  Widget _buildDiscountSection({bool isDisabled = false}) {
    final isInactive = offer.isLocked || isDisabled;
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isInactive
                  ? [const Color(0xFFD9E1EB), const Color(0xFFCBD5E1)]
                  : [offer.color, offer.secondaryColor],
            ),
          ),
        ),

        Positioned(
          top: -16,
          left: -13,
          child: _CircleContainer(size: 55, isLocked: isInactive),
        ),
        Positioned(
          bottom: -20,
          right: -18,
          child: _CircleContainer(size: 55, isLocked: isInactive),
        ),

        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BodyTextColors(
                title: offer.discount,
                color: isInactive ? AppColors.darkGrey : AppColors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
              const SizedBox(height: 3),
              BodyTextColors(
                title: offer.discountLabel,
                color: isInactive ? AppColors.darkGrey : AppColors.white,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.7,
              ),
              if (offer.isLocked) ...[
                const SizedBox(height: 8),
                Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: AppColors.darkGrey,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.lock,
                    size: 12,
                    color: AppColors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _BuildOfferDetails extends StatelessWidget {
  const _BuildOfferDetails({
    required this.offer,
    required this.onApply,
    required this.isApplied,
    this.isApplying = false,
    this.isDisabled = false,
  });

  final PromoOffer offer;
  final VoidCallback onApply;
  final bool isApplied;
  final bool isApplying;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    final isInactive = offer.isLocked || isDisabled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: DashedCodeTag(
                code: offer.code,
                color: isInactive ? AppColors.darkGrey : offer.color,
                isLocked: isInactive,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.copy, size: 20, color: Colors.grey),
              tooltip: 'Copy',
              onPressed: offer.offerCouponApplied == true
                  ? null
                  : () {
                      Clipboard.setData(ClipboardData(text: offer.code));
                      CustomToast.show(
                        context,
                        title: "Offer Code copied successfully",
                      );
                    },
            ),
          ],
        ),

        const SizedBox(height: 10),

        HeaderTextBlack(
          title: offer.title,
          overflow: TextOverflow.ellipsis,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        const SizedBox(height: 5),
        BodyTextHint(
          title: offer.description,
          overflow: TextOverflow.ellipsis,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
        const Spacer(),
        SizedBox(
          height: 30,
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isApplying
                ? null
                : (isApplied
                      ? null
                      : (isDisabled
                            ? () {
                                Clipboard.setData(
                                  ClipboardData(text: offer.code),
                                );
                                CustomToast.show(
                                  context,
                                  title: "Offer Code copied successfully",
                                );
                              }
                            : onApply)),
            style: ElevatedButton.styleFrom(
              backgroundColor: (isApplied || isDisabled)
                  ? AppColors.scaffoldBackgroundDark
                  : offer.color,
              disabledBackgroundColor: AppColors.scaffoldBackgroundDark,
              foregroundColor: (isApplied || isDisabled)
                  ? AppColors.darkGrey
                  : AppColors.white,
              disabledForegroundColor: AppColors.bgGrey,
              elevation: 0,
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: isApplying
                ? const Center(
                    child: SizedBox(
                      height: 14,
                      width: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                  )
                : BodyTextColors(
                    title: isApplied
                        ? 'Applied ✓'
                        : (isDisabled ? 'Copied' : 'Apply'),
                    fontSize: 11,
                    color: (isApplied || isDisabled)
                        ? AppColors.darkGrey
                        : AppColors.white,
                    fontWeight: FontWeight.w600,
                  ),
          ),
        ),
      ],
    );
  }
}

class DashedCodeTag extends StatelessWidget {
  final String code;
  final Color color;
  final bool isLocked;

  const DashedCodeTag({
    super.key,
    required this.code,
    required this.color,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedBorderPainter(color: color),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        child: BodyTextColors(
          title: code,
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _CircleContainer extends StatelessWidget {
  const _CircleContainer({required this.size, required this.isLocked});

  final double size;
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: isLocked ? 0.08 : 0.075),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;

  _DashedBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const dashWidth = 3.0;
    const dashSpace = 2.0;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          const Radius.circular(5),
        ),
      );

    for (final metric in path.computeMetrics()) {
      double distance = 0;

      while (distance < metric.length) {
        final end = (distance + dashWidth).clamp(0.0, metric.length);

        canvas.drawPath(metric.extractPath(distance, end), paint);

        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
