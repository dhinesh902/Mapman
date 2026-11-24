import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mapman/controller/offer_controller.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/utils/constants/enums.dart';
import 'package:mapman/utils/constants/text_styles.dart';
import 'package:mapman/utils/extensions/string_extensions.dart';
import 'package:mapman/views/widgets/action_bar.dart';
import 'package:mapman/views/widgets/custom_buttons.dart';
import 'package:mapman/views/widgets/custom_dialogues.dart';
import 'package:mapman/views/widgets/custom_safearea.dart';
import 'package:mapman/views/widgets/custom_snackbar.dart';
import 'package:mapman/views/widgets/custom_textfield.dart';
import 'package:provider/provider.dart';

class WalletsPage extends StatefulWidget {
  const WalletsPage({super.key});

  @override
  State<WalletsPage> createState() => _WalletsPageState();
}

class _WalletsPageState extends State<WalletsPage> {
  late OfferController offerController;
  final TextEditingController _couponController = TextEditingController();
  bool _isApplying = false;

  @override
  void initState() {
    super.initState();
    offerController = context.read<OfferController>();
    final copiedCode = offerController.copiedCouponCode;
    if (copiedCode != null && copiedCode.isNotEmpty) {
      _couponController.text = copiedCode;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      offerController.clearCopiedCoupon();
      offerController.getWalletBalance();
      offerController.getTransactionHistory();
    });
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  Future<void> _applyCoupon() async {
    final code = _couponController.text.trim();
    if (code.isEmpty) {
      CustomToast.show(
        context,
        title: 'Please enter a coupon code',
        isError: true,
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isApplying = true;
    });

    try {
      final couponId = offerController.copiedCouponId;

      final response = await offerController.applyCoupons(
        couponCode: code,
        couponId: couponId,
      );

      if (!mounted) return;

      if (response.status == Status.COMPLETED) {
        _couponController.clear();
        offerController.clearCopiedCoupon();
        offerController.getWalletBalance();
        await CustomDialogues.showSuccessDialog(
          context,
          title: 'SuccessFully Applied!',
          body: response.data?.toString() ?? 'Coupon applied successfully',
        );
        if (!mounted) return;
      } else {
        CustomToast.show(
          context,
          title: response.message ?? 'Failed to apply coupon',
          isError: true,
        );
      }
    } catch (e) {
      if (mounted) {
        CustomToast.show(context, title: e.toString(), isError: true);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isApplying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    offerController = context.watch<OfferController>();
    final wallet = offerController.walletBalanceResponse.data ?? 0;
    return CustomSafeArea(
      color: AppColors.scaffoldBackgroundDark,
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackgroundDark,
        appBar: const ActionBar(title: 'Wallets'),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: ListView(
            children: [
              Container(
                width: double.infinity,
                height: 215,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF0F172A),
                      Color(0xFF1E293B),
                      AppColors.primary,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.12),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.22),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Subtle geometric background accents
                    Positioned(
                      right: -30,
                      top: -40,
                      child: Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -50,
                      bottom: -50,
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.04),
                        ),
                      ),
                    ),

                    // Card Content
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Top Header
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.credit_card_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'CORPORATE WALLET',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.18),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.circle,
                                      color: Color(0xFF10B981),
                                      size: 7,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'ACTIVE',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.8,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          // Center: Balance
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Available Balance',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                offerController.walletBalanceResponse.status ==
                                        Status.COMPLETED
                                    ? '₹ $wallet'
                                    : "......",
                                style: GoogleFonts.outfit(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                            ],
                          ),

                          // Bottom Row: Account Details + Withdraw Button
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ACCOUNT ID',
                                    style: TextStyle(
                                      color: Colors.white.withValues(
                                        alpha: 0.60,
                                      ),
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Material(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () {
                                    // context.pushNamed(
                                    //   AppRoutes.paymentScreen,
                                    //   extra: '$wallet',
                                    // );
                                    CustomToast.show(
                                      context,
                                      title: "Coming Soon!!!",
                                    );
                                  },
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 9,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.north_east_rounded,
                                          color: Color(0xFF0F172A),
                                          size: 15,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'Withdraw',
                                          style: TextStyle(
                                            color: Color(0xFF0F172A),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Corporate Coupon Redemption Card
              Container(
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBackground,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.primaryBorder.withValues(alpha: 0.35),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkGrey.withValues(alpha: 0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.confirmation_number_outlined,
                            color: AppColors.primary,
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            HeaderTextBlack(
                              title: 'Redeem Coupon',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            BodyTextHint(
                              title:
                                  'Enter promo code to credit wallet balance',
                              fontSize: 11,
                              fontWeight: FontWeight.w400,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: CustomTextField(
                            title: 'COUPON CODE',
                            controller: _couponController,
                            hintText: 'Enter coupon code',
                            textCapitalization: TextCapitalization.characters,
                            inputAction: TextInputAction.done,
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 95,
                          height: 48,
                          child: CustomFullButton(
                            onTap: _isApplying ? () {} : _applyCoupon,
                            title: '',
                            borderRadius: 6,
                            color: AppColors.primary,
                            child: Center(
                              child: _isApplying
                                  ? const SizedBox(
                                      height: 18,
                                      width: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Apply',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              // Activity Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const HeaderTextBlack(
                    title: 'Recent Activity',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: const Text(
                      'View All',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Activity List
              Builder(
                builder: (context) {
                  switch (offerController.transactionData.status) {
                    case Status.INITIAL:
                    case Status.LOADING:
                      return CustomLoadingIndicator();
                    case Status.COMPLETED:
                      final transactions =
                          offerController.transactionData.data ?? [];

                      if (transactions.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 100),
                          child: NoDataText(title: 'No transactions found'),
                        );
                      }
                      return ListView.separated(
                        shrinkWrap: true,
                        physics: const BouncingScrollPhysics(),
                        itemCount: transactions.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final transaction = transactions[index];
                          return Container(
                            decoration: BoxDecoration(
                              color: AppColors.scaffoldBackground,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.bgGrey.withValues(alpha: 0.5),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.darkGrey.withValues(
                                    alpha: 0.04,
                                  ),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(10),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 13,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(9),
                                      decoration: BoxDecoration(
                                        color: GenericColors.darkGreen
                                            .withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        Icons.wallet,
                                        color: GenericColors.darkGreen,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          HeaderTextBlack(
                                            title:
                                                'Amount - ${transaction.amount}',
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          SizedBox(height: 5),
                                          BodyTextHint(
                                            title:
                                                '${transaction.createdAt?.capitalize()}',
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Column(
                                      children: [
                                        Row(
                                          children: [
                                            BodyTextHint(
                                              title: 'Mode - ',
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                            HeaderTextPrimary(
                                              title: '${transaction.mode}',
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ],
                                        ),
                                        SizedBox(height: 5),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 7,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: GenericColors.darkGreen
                                                .withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(
                                              4,
                                            ),
                                          ),
                                          child: Text(
                                            '${transaction.status?.capitalize()}',
                                            style: TextStyle(
                                              color: GenericColors.darkGreen,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    case Status.ERROR:
                      return CustomErrorTextWidget(
                        title: offerController.transactionData.message ?? '',
                      );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
