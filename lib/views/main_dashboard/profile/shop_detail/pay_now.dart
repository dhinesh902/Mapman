import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mapman/controller/offer_controller.dart';
import 'package:mapman/controller/profile_controller.dart';
import 'package:mapman/model/transaction_model.dart';
import 'package:mapman/routes/app_routes.dart';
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
import 'package:url_launcher/url_launcher.dart';

class PayNow extends StatefulWidget {
  const PayNow({super.key, required this.shopId, this.shopName = ''});

  final int shopId;
  final String shopName;

  @override
  State<PayNow> createState() => _PayNowState();
}

class _PayNowState extends State<PayNow> {
  late OfferController offerController;
  double _amount = 0;
  final TextEditingController _couponController = TextEditingController();
  late TextEditingController _upiIdController;
  UpiApp _selectedUpiApp = UpiApp.googlePay;
  int? _appliedCouponId;

  @override
  void initState() {
    super.initState();
    offerController = context.read<OfferController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _upiIdController = TextEditingController(
        text: context.read<ProfileController>().upiResponse.data ?? '',
      );
      offerController.clearPayViaUpi();
      if (offerController.allOffersData.data == null ||
          offerController.allOffersData.data!.isEmpty) {
        offerController.fetchAllOffers();
      }
      if (widget.shopId != 0) {
        offerController.getShopOffers(shopId: widget.shopId);
      }
    });
  }

  @override
  void dispose() {
    _couponController.dispose();
    _upiIdController.dispose();
    super.dispose();
  }

  int? _resolveCouponId(OfferController offerController) {
    if (_appliedCouponId != null) return _appliedCouponId;
    final code = _couponController.text.trim().toUpperCase();
    if (code.isEmpty) return null;
    final offers = offerController.allOffersData.data ?? [];
    for (final offer in offers) {
      if ((offer.offerCouponCode?.toUpperCase() == code) ||
          ('OFFER${offer.id}'.toUpperCase() == code)) {
        return offer.id;
      }
    }
    return null;
  }

  String _getAppName(UpiApp app) {
    switch (app) {
      case UpiApp.googlePay:
        return 'Google Pay';
      case UpiApp.phonePe:
        return 'PhonePe';
      case UpiApp.paytm:
        return 'Paytm';
    }
  }

  Future<void> _handleBackAction(
    BuildContext context,
    bool isCouponApplied,
  ) async {
    if (!isCouponApplied) {
      if (context.mounted) {
        context.pop();
      }
      return;
    }

    await CustomDialogues().showRemoveOfferDialogue(
      context,
      onTap: () async {
        final code = _couponController.text.trim();
        final oc = context.read<OfferController>();
        if (code.isNotEmpty) {
          await oc.applyOfferCoupon(
            amount: _amount,
            offerCouponCode: code,
            applyType: 'notApply',
          );
        }
        oc.clearApplyOfferCoupon();
        if (mounted) {
          setState(() {
            _appliedCouponId = null;
          });
          _couponController.clear();
          context.pop();
        }
      },
    );
  }

  Future<void> launchUpiPayment({
    required UpiApp app,
    required String upiId,
    required String payeeName,
    required String amount,
    String transactionNote = 'Payment',
  }) async {
    final encodedPn = Uri.encodeComponent(payeeName);
    final encodedTn = Uri.encodeComponent(transactionNote);
    final numAmount = double.tryParse(amount)?.toStringAsFixed(2) ?? amount;

    // 1. Build app-specific candidate URIs (deep-link and standard format)
    final List<String> urlCandidates = [];
    switch (app) {
      case UpiApp.googlePay:
        final scheme = defaultTargetPlatform == TargetPlatform.iOS
            ? 'gpay'
            : 'tez';
        urlCandidates.add(
          '$scheme://upi/pay?pa=$upiId&pn=$encodedPn&am=$numAmount&cu=INR&tn=$encodedTn',
        );
        break;
      case UpiApp.phonePe:
        // PhonePe uses phonepe://pay?pa=...
        urlCandidates.add(
          'phonepe://pay?pa=$upiId&pn=$encodedPn&am=$numAmount&cu=INR&tn=$encodedTn',
        );
        urlCandidates.add(
          'phonepe://upi/pay?pa=$upiId&pn=$encodedPn&am=$numAmount&cu=INR&tn=$encodedTn',
        );
        break;
      case UpiApp.paytm:
        // Paytm uses paytmmp://pay?pa=...
        urlCandidates.add(
          'paytmmp://pay?pa=$upiId&pn=$encodedPn&am=$numAmount&cu=INR&tn=$encodedTn',
        );
        urlCandidates.add(
          'paytmmp://upi/pay?pa=$upiId&pn=$encodedPn&am=$numAmount&cu=INR&tn=$encodedTn',
        );
        break;
    }

    // Generic UPI fallback
    urlCandidates.add(
      'upi://pay?pa=$upiId&pn=$encodedPn&am=$numAmount&cu=INR&tn=$encodedTn',
    );

    // 2. Launch the external app with fallback
    try {
      bool launched = false;
      for (final candidate in urlCandidates) {
        final uri = Uri.parse(candidate);
        if (await canLaunchUrl(uri)) {
          final res = await launchUrl(
            uri,
            mode: LaunchMode.externalApplication,
          );
          if (res) {
            launched = true;
            break;
          }
        }
      }

      if (!launched) {
        if (mounted) {
          CustomToast.show(
            context,
            title:
                'Could not launch ${_getAppName(app)}. Please ensure the app is installed.',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        CustomToast.show(
          context,
          title: 'Unable to open ${_getAppName(app)}: $e',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    offerController = context.watch<OfferController>();
    final appliedData = offerController.applyOfferCouponData.data;
    final bool isCouponApplied =
        offerController.applyOfferCouponData.status == Status.COMPLETED &&
        appliedData != null &&
        appliedData.applyType == 'apply';

    final num discountAmount = isCouponApplied
        ? (appliedData.couponDiscountAmount ?? 0)
        : 0;
    final num totalPay = isCouponApplied
        ? (appliedData.totalPay ?? _amount)
        : _amount;
    final num cashbackEarn = isCouponApplied
        ? (appliedData.cashbackEarn ?? 0)
        : 0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleBackAction(context, isCouponApplied);
      },
      child: CustomSafeArea(
        child: Scaffold(
          backgroundColor: AppColors.scaffoldBackgroundDark,
          appBar: ActionBar(
            title: 'Pay Now',
            onTap: () async {
              await _handleBackAction(context, isCouponApplied);
            },
          ),
          body: ListView(
            padding: EdgeInsets.all(10),
            children: [
              CustomTextField(
                title: "Paying to",
                controller: _upiIdController,
                hintText: "Enter upi id",
                isReadOnly: true,
                suffixWidget: Container(
                  width: 100,
                  margin: EdgeInsetsGeometry.symmetric(vertical: 10),
                  padding: EdgeInsets.symmetric(horizontal: 2),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: GenericColors.darkGreen,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: BodyTextColors(
                    title: widget.shopName.capitalize(),
                    fontSize: 13,
                    textAlign: TextAlign.center,
                    fontWeight: FontWeight.w300,
                    color: AppColors.white,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                inputAction: TextInputAction.none,
              ),
              SizedBox(height: 20),
              AmountSelectionCard(
                initialAmount: _amount,
                onAmountChanged: (val) {
                  setState(() {
                    _amount = val;
                  });
                  if (isCouponApplied && _couponController.text.isNotEmpty) {
                    context.read<OfferController>().applyOfferCoupon(
                      amount: _amount,
                      offerCouponCode: _couponController.text.trim(),
                      applyType: 'apply',
                    );
                  }
                },
              ),
              SizedBox(height: 20),
              AppliedCouponCard(
                couponController: _couponController,
                savedAmount: discountAmount.toDouble(),
                isApplied: isCouponApplied,
                isLoading:
                    offerController.applyOfferCouponData.status ==
                    Status.LOADING,
                shopId: widget.shopId,
                amount: _amount,
                onApply: () async {
                  final code = _couponController.text.trim();
                  if (code.isEmpty) return;
                  final res = await offerController.applyOfferCoupon(
                    amount: _amount,
                    offerCouponCode: code,
                    applyType: 'apply',
                  );
                  if (!context.mounted) return;
                  if (res.status == Status.COMPLETED && res.data != null) {
                    setState(() {
                      _appliedCouponId =
                          res.data?.couponId ??
                          _resolveCouponId(offerController);
                    });
                    CustomToast.show(
                      context,
                      title: 'Coupon applied successfully',
                    );
                  } else {
                    CustomToast.show(
                      context,
                      title: res.message ?? 'Failed to apply coupon',
                    );
                  }
                },
                onRemove: () async {
                  final code = _couponController.text.trim();
                  await offerController.applyOfferCoupon(
                    amount: _amount,
                    offerCouponCode: code,
                    applyType: 'notApply',
                  );
                  offerController.clearApplyOfferCoupon();
                  setState(() {
                    _appliedCouponId = null;
                  });
                  _couponController.clear();
                },
                onViewCouponsTapped: () async {
                  if (_amount == 0) {
                    CustomToast.show(
                      context,
                      title: "Please enter amount",
                      isError: true,
                    );
                    return;
                  }
                  final selectedCode = await context.pushNamed(
                    AppRoutes.viewCoupons,
                    extra: {'shopId': widget.shopId, 'amount': _amount},
                  );
                  if (selectedCode != null &&
                      selectedCode is String &&
                      selectedCode.isNotEmpty) {
                    _couponController.text = selectedCode;
                    setState(() {
                      _appliedCouponId = _resolveCouponId(
                        context.read<OfferController>(),
                      );
                    });
                  }
                },
              ),
              SizedBox(height: 20),
              Container(
                padding: EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadiusGeometry.circular(15),
                ),
                child: Column(
                  children: [
                    _AmountDisplayRow(
                      title: 'Amount',
                      value: '₹${_amount.toStringAsFixed(0)}',
                    ),
                    SizedBox(height: 10),
                    _AmountDisplayRow(
                      title: 'Coupon discount',
                      value: isCouponApplied
                          ? '- ₹${discountAmount.toStringAsFixed(0)}'
                          : '-',
                    ),
                    SizedBox(height: 10),
                    Divider(color: GenericColors.borderGrey),
                    Row(
                      children: [
                        HeaderTextBlack(
                          title: 'Total payable',
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        Spacer(),
                        HeaderTextBlack(
                          title: '₹${totalPay.toStringAsFixed(0)}',
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ],
                    ),
                    if (cashbackEarn > 0) ...[
                      SizedBox(height: 10),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadiusGeometry.circular(10),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 15,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: BodyTextColors(
                                title: 'Cashback you will earn',
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                color: GenericColors.darkGreen,
                              ),
                            ),
                            BodyTextColors(
                              title: '+ ₹${cashbackEarn.toStringAsFixed(2)}',
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: GenericColors.darkGreen,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: 20),
              BodyTextHint(
                title: 'Pay using',
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              SizedBox(height: 20),
              _PaymentCard(
                titleHeader: 'G',
                title: 'Google Pay',
                color: AppColors.primary,
                isSelected: _selectedUpiApp == UpiApp.googlePay,
                onTap: () {
                  setState(() {
                    _selectedUpiApp = UpiApp.googlePay;
                  });
                },
              ),
              SizedBox(height: 15),
              _PaymentCard(
                titleHeader: 'P',
                title: 'PhonePe',
                color: AppColors.violet,
                isSelected: _selectedUpiApp == UpiApp.phonePe,
                onTap: () {
                  setState(() {
                    _selectedUpiApp = UpiApp.phonePe;
                  });
                },
              ),
              SizedBox(height: 15),
              _PaymentCard(
                titleHeader: 'P',
                title: 'Paytm',
                color: GenericColors.darkGreen,
                isSelected: _selectedUpiApp == UpiApp.paytm,
                onTap: () {
                  setState(() {
                    _selectedUpiApp = UpiApp.paytm;
                  });
                },
              ),
              SizedBox(height: 25),
              CustomFullButton(
                title: 'Pay ₹${totalPay.toStringAsFixed(0)}',
                onTap:
                    (offerController.payViaUpiData.status == Status.LOADING ||
                        offerController.payNowData.status == Status.LOADING)
                    ? () {}
                    : () async {
                        if (_amount <= 0 || totalPay <= 0) {
                          CustomToast.show(
                            context,
                            title: 'Please enter a valid amount',
                            isError: true,
                          );
                          return;
                        }

                        if (!isCouponApplied) {
                          CustomToast.show(
                            context,
                            title: 'Please apply a coupon to proceed',
                            isError: true,
                          );
                          return;
                        }

                        final payeeUpi = _upiIdController.text.trim().isNotEmpty
                            ? _upiIdController.text.trim()
                            : "";
                        final payeeName = widget.shopName.isNotEmpty
                            ? widget.shopName
                            : '';
                        final appliedCode = _couponController.text;

                        final res = await offerController.payViaUpi(
                          offerHistoryData: OfferHistoryData(
                            shopId: widget.shopId,
                            shopName: widget.shopName,
                            amount: _amount,
                            couponDiscount: discountAmount,
                            totalPay: totalPay,
                            offerCouponCode: appliedCode,
                            paymentMethod: _getAppName(_selectedUpiApp),
                          ),
                        );

                        if (!context.mounted) return;

                        if (res.status == Status.COMPLETED) {
                          if (res.data != null && res.data!.isNotEmpty) {
                            CustomToast.show(context, title: res.data!);
                            await offerController.applyOfferCoupon(
                              amount: _amount,
                              offerCouponCode: appliedCode,
                              applyType: 'notApply',
                            );
                            _couponController.clear();
                          }
                          await launchUpiPayment(
                            app: _selectedUpiApp,
                            upiId: payeeUpi,
                            payeeName: payeeName,
                            amount: totalPay.toStringAsFixed(2),
                          );
                        } else {
                          CustomToast.show(context, title: res.message ?? '');
                        }
                      },
                isDialogue: true,
                child:
                    (offerController.payViaUpiData.status == Status.LOADING ||
                        offerController.payNowData.status == Status.LOADING)
                    ? Center(
                        child: const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                      )
                    : null,
              ),
              SizedBox(height: 15),
              BodyTextHint(
                title:
                    'You will be redirected to your selected UPI app to complete the payment.',
                fontSize: 12,
                textAlign: TextAlign.center,
                fontWeight: FontWeight.w400,
              ),
              SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.titleHeader,
    required this.title,
    required this.color,
    required this.onTap,
    this.isSelected = false,
  });

  final String titleHeader, title;
  final Color color;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadiusGeometry.circular(10),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withValues(alpha: .1),
              ),
              alignment: Alignment.center,
              child: BodyTextColors(
                title: titleHeader,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            SizedBox(width: 20),
            Expanded(
              child: HeaderTextBlack(
                title: title,
                fontSize: 16,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            SizedBox(width: 20),
            Icon(
              isSelected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked,
              size: 22,
              color: isSelected ? color : AppColors.darkGrey,
            ),
          ],
        ),
      ),
    );
  }
}

class AmountSelectionCard extends StatefulWidget {
  final double initialAmount;
  final ValueChanged<double>? onAmountChanged;

  const AmountSelectionCard({
    super.key,
    this.initialAmount = 0,
    this.onAmountChanged,
  });

  @override
  State<AmountSelectionCard> createState() => _AmountSelectionCardState();
}

class _AmountSelectionCardState extends State<AmountSelectionCard> {
  late TextEditingController _amountController;

  @override
  void initState() {
    super.initState();

    _amountController = TextEditingController();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.whiteText,
        borderRadius: BorderRadius.circular(15),
        border: const Border(
          left: BorderSide(color: AppColors.primary, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BodyTextHint(
            title: 'Enter The Amount',
            fontSize: 10,
            fontWeight: FontWeight.w300,
          ),

          const SizedBox(height: 10),

          TextFormField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            onChanged: (val) {
              final parsed = double.tryParse(val) ?? 0.0;
              if (widget.onAmountChanged != null) {
                widget.onAmountChanged!(parsed);
              }
            },
            style: AppTextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: AppColors.darkText,
            ).textStyle,
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              border: InputBorder.none,
              prefixIcon: Icon(
                Icons.currency_rupee_outlined,
                size: 22,
                color: AppColors.darkText,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.transparent),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.transparent),
              ),
              contentPadding: EdgeInsets.zero,
              fillColor: AppColors.scaffoldBackgroundDark,
              filled: true,
            ),
          ),
        ],
      ),
    );
  }
}

class AppliedCouponCard extends StatelessWidget {
  final TextEditingController couponController;
  final double savedAmount;
  final VoidCallback? onRemove;
  final VoidCallback? onApply;
  final VoidCallback? onViewCouponsTapped;
  final bool isApplied;
  final bool isLoading;
  final int shopId;
  final num amount;

  const AppliedCouponCard({
    super.key,
    required this.couponController,
    required this.savedAmount,
    this.onRemove,
    this.onApply,
    this.onViewCouponsTapped,
    this.isApplied = false,
    this.isLoading = false,
    required this.shopId,
    this.amount = 250,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: const Border(
          left: BorderSide(color: AppColors.primary, width: 3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BodyTextHint(
            title: 'Apply coupon code',
            fontSize: 11,
            fontWeight: FontWeight.w300,
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: couponController,
                  enabled: !isApplied,
                  style: AppTextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.darkText,
                  ).textStyle,
                  cursorColor: AppColors.primary,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    fillColor: AppColors.scaffoldBackgroundDark,
                    filled: true,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.transparent),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 10,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Colors.transparent),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 100,
                child: CustomFullButton(
                  isDialogue: true,
                  color: isApplied ? Colors.red.shade400 : AppColors.primary,
                  title: isApplied ? 'Remove' : 'Apply',
                  onTap: isApplied ? (onRemove ?? () {}) : (onApply ?? () {}),
                ),
              ),
            ],
          ),

          if (isApplied && savedAmount > 0) ...[
            const SizedBox(height: 10),
            BodyTextColors(
              title:
                  '${couponController.text} applied. You saved ₹${savedAmount.toStringAsFixed(0)}!',
              fontSize: 13,
              color: GenericColors.darkGreen,
              fontWeight: FontWeight.w500,
            ),
          ],

          const SizedBox(height: 10),

          InkWell(
            onTap:
                onViewCouponsTapped ??
                () {
                  context.pushNamed(
                    AppRoutes.viewCoupons,
                    extra: {'shopId': shopId, 'amount': amount},
                  );
                },
            child: const HeaderTextPrimary(
              title: 'View available coupons  >',
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _AmountDisplayRow extends StatelessWidget {
  const _AmountDisplayRow({required this.title, required this.value});

  final String title, value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: BodyTextHint(
            title: title,
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
        HeaderTextBlack(
          title: value,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ],
    );
  }
}
