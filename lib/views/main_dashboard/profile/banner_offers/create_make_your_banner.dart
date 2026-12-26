import 'dart:io';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:mapman/controller/home_controller.dart';
import 'package:mapman/routes/app_routes.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/utils/constants/enums.dart';
import 'package:mapman/utils/constants/text_styles.dart';
import 'package:mapman/views/widgets/action_bar.dart';
import 'package:mapman/views/widgets/custom_buttons.dart';
import 'package:mapman/views/widgets/custom_containers.dart';
import 'package:mapman/views/widgets/custom_safearea.dart';
import 'package:mapman/views/widgets/custom_snackbar.dart';
import 'package:mapman/views/widgets/custom_textfield.dart';
import 'package:provider/provider.dart';
import 'package:mapman/controller/offer_controller.dart';
import 'package:mapman/controller/profile_controller.dart';
import 'package:mapman/views/widgets/custom_dialogues.dart';
import 'package:mapman/model/offers_model.dart';
import 'package:mapman/model/payment_model.dart';
import 'package:mapman/model/shop_detail_model.dart';
import 'package:mapman/service/ios_iap_service.dart';
import 'package:mapman/utils/storage/session_manager.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class CreateMakeYourBanner extends StatefulWidget {
  final BannerData? banner;

  const CreateMakeYourBanner({super.key, this.banner});

  @override
  State<CreateMakeYourBanner> createState() => _CreateMakeYourBannerState();
}

class _CreateMakeYourBannerState extends State<CreateMakeYourBanner> {
  late OfferController offerController;
  late TextEditingController titleController,
      descriptionController,
      ctaController;
  final formKey = GlobalKey<FormState>();

  String bannerBackgroundImage = "";
  String selectedFont = "Roboto";
  final ValueNotifier<ShopDetailData?> selectedShopNotifier = ValueNotifier(
    null,
  );
  final ValueNotifier<List<DateTime>> selectedDatesNotifier = ValueNotifier([]);
  final ValueNotifier<DateTime?> focusedDateNotifier = ValueNotifier(null);

  Razorpay? _razorpay;
  IosIapService? _iosIapService;
  BannerData? _pendingBannerData;
  String? _pendingRazorpayOrderId;
  bool _isIapLoadingOpen = false;

  Color _fontColor = AppColors.primary;
  Color _shopTextColor = AppColors.primary;
  Gradient _backgroundGradient = const LinearGradient(
    colors: [AppColors.primary, AppColors.primary],
  );

  Color _parseColor(String? hexString, Color defaultColor) {
    if (hexString == null || hexString.isEmpty) return defaultColor;
    final hex = hexString.replaceFirst('#', '').trim();
    if (hex.isEmpty) return defaultColor;
    final buffer = StringBuffer();
    if (hex.length == 6) {
      buffer.write('FF');
      buffer.write(hex);
    } else if (hex.length == 3) {
      buffer.write('FF');
      buffer.write(hex[0]);
      buffer.write(hex[0]);
      buffer.write(hex[1]);
      buffer.write(hex[1]);
      buffer.write(hex[2]);
      buffer.write(hex[2]);
    } else if (hex.length == 8) {
      buffer.write(hex);
    } else {
      buffer.write(hex);
    }
    try {
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (e) {
      return defaultColor;
    }
  }

  Gradient _parseGradient(String? hexString, Color defaultColor) {
    if (hexString == null || hexString.isEmpty) {
      return LinearGradient(colors: [defaultColor, defaultColor]);
    }
    final parts = hexString.split(',');
    List<Color> colors = [];
    for (var part in parts) {
      final color = _parseColor(part.trim(), Colors.transparent);
      if (color != Colors.transparent) {
        colors.add(color);
      }
    }
    if (colors.isEmpty) {
      return LinearGradient(colors: [defaultColor, defaultColor]);
    } else if (colors.length == 1) {
      return LinearGradient(colors: [colors.first, colors.first]);
    }
    return LinearGradient(colors: colors);
  }

  void _showColorPicker(
    BuildContext context,
    Color currentColor,
    Function(Color) onColorSelected,
  ) {
    final colors = [
      Colors.black,
      Colors.white,
      Colors.red,
      Colors.green,
      Colors.blue,
      Colors.yellow,
      Colors.orange,
      Colors.purple,
      Colors.pink,
      Colors.teal,
      Colors.cyan,
      Colors.brown,
      Colors.grey,
      Colors.indigo,
      Colors.lime,
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 300,
          child: Column(
            children: [
              HeaderTextBlack(
                title: "Select Color",
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: colors.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        onColorSelected(colors[index]);
                        Navigator.pop(context);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: colors[index],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildColorSelector({
    required String title,
    required Color selectedColor,
    required Function(Color) onColorSelected,
  }) {
    final hexColor =
        '#${selectedColor.toARGB32().toRadixString(16).substring(2).toUpperCase()}';

    return InkWell(
      onTap: () => _showColorPicker(context, selectedColor, onColorSelected),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200, width: 1),
        ),
        child: Row(
          children: [
            // Color Preview
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: selectedColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
                boxShadow: [
                  BoxShadow(
                    color: selectedColor.withValues(alpha: 0.20),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.palette_outlined,
                color: Colors.white,
                size: 21,
              ),
            ),

            const SizedBox(width: 14),

            // Title and Hex Code
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  HeaderTextBlack(
                    title: title,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: selectedColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      BodyTextHint(
                        title: hexColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Change Button
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                children: [
                  HeaderTextPrimary(
                    title: 'Change',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.keyboard_arrow_right_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showGradientPicker(
    BuildContext context,
    Gradient currentGradient,
    Function(Gradient) onGradientSelected,
  ) {
    final gradients = [
      LinearGradient(colors: [Colors.pink, Colors.blue]),
      LinearGradient(colors: [Colors.purple, Colors.orange]),
      LinearGradient(colors: [Colors.teal, Colors.green]),
      LinearGradient(colors: [Colors.red, Colors.yellow]),
      LinearGradient(colors: [Colors.indigo, Colors.cyan]),
      LinearGradient(colors: [Colors.black, Colors.grey]),
      LinearGradient(colors: [Colors.blue, Colors.lightBlueAccent]),
      LinearGradient(colors: [Colors.green, Colors.lightGreenAccent]),
      LinearGradient(colors: [Colors.red, Colors.pinkAccent]),
      LinearGradient(colors: [Colors.orange, Colors.deepOrangeAccent]),
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          height: 250,
          child: Column(
            children: [
              HeaderTextBlack(
                title: "Select Background Color",
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: gradients.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () {
                        onGradientSelected(gradients[index]);
                        Navigator.pop(context);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: gradients[index],
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 1,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGradientSelector({
    required String title,
    required Gradient selectedGradient,
    required Function(Gradient) onGradientSelected,
  }) {
    final List<Color> gradientColors = selectedGradient is LinearGradient
        ? selectedGradient.colors
        : selectedGradient is RadialGradient
        ? selectedGradient.colors
        : [AppColors.primary];

    final String gradientText = gradientColors
        .map(
          (color) =>
              '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
        )
        .join(' → ');

    return InkWell(
      onTap: () =>
          _showGradientPicker(context, selectedGradient, onGradientSelected),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200, width: 1),
        ),
        child: Row(
          children: [
            // Gradient Preview
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                gradient: selectedGradient,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black.withValues(alpha: 0.06)),
                boxShadow: [
                  BoxShadow(
                    color: gradientColors.first.withValues(alpha: 0.20),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: const Icon(
                Icons.gradient_rounded,
                color: Colors.white,
                size: 23,
              ),
            ),

            const SizedBox(width: 14),

            // Title and Gradient Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  HeaderTextBlack(
                    title: title,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),

                  const SizedBox(height: 7),

                  // Gradient Color Stops
                  Row(
                    children: [
                      ...gradientColors
                          .take(5)
                          .map(
                            (color) => Container(
                              width: 13,
                              height: 13,
                              margin: const EdgeInsets.only(right: 4),
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.grey.withValues(alpha: 0.25),
                                ),
                              ),
                            ),
                          ),
                      if (gradientColors.length > 5)
                        BodyTextHint(
                          title: '+${gradientColors.length - 5}',
                          fontSize: 10,
                        ),
                    ],
                  ),

                  const SizedBox(height: 5),

                  BodyTextHint(
                    title: gradientText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  HeaderTextPrimary(
                    title: 'Change',
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.keyboard_arrow_right_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    offerController = context.read<OfferController>();
    if (Platform.isIOS) {
      _iosIapService = IosIapService()
        ..initialize(
          onPurchased: (_) async {
            if (!mounted) return;
            _closeIapLoadingIfOpen();
            final bannerData = _pendingBannerData;
            if (bannerData != null) {
              await _submitBanner(bannerData);
            }
          },
          onError: (message) {
            if (!mounted) return;
            _closeIapLoadingIfOpen();
            _pendingBannerData = null;
            CustomToast.show(context, title: message, isError: true);
          },
          onCanceled: () {
            if (!mounted) return;
            _closeIapLoadingIfOpen();
            _pendingBannerData = null;
            CustomToast.show(
              context,
              title: 'Purchase canceled',
              isError: true,
            );
          },
        );
    } else {
      _razorpay = Razorpay();
      _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
      _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
      _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    }
    selectedFont = widget.banner?.font ?? 'Roboto';
    titleController = TextEditingController(
      text: widget.banner?.headerText ?? "",
    );
    descriptionController = TextEditingController(
      text: widget.banner?.description ?? "",
    );
    ctaController = TextEditingController(text: widget.banner?.cta ?? "");

    if (widget.banner != null) {
      bannerBackgroundImage = widget.banner?.backgroundImage ?? "";
      if (widget.banner?.fontColor != null &&
          widget.banner!.fontColor!.isNotEmpty) {
        _fontColor = _parseColor(widget.banner!.fontColor, _fontColor);
      }
      if (widget.banner?.headerColor != null &&
          widget.banner!.headerColor!.isNotEmpty) {
        _shopTextColor = _parseColor(
          widget.banner!.headerColor,
          _shopTextColor,
        );
      } else if (widget.banner?.fontColor != null &&
          widget.banner!.fontColor!.isNotEmpty) {
        _shopTextColor = _fontColor;
      }
      if (widget.banner?.backgroundColor != null &&
          widget.banner!.backgroundColor!.isNotEmpty) {
        _backgroundGradient = _parseGradient(
          widget.banner!.backgroundColor,
          AppColors.primary,
        );
      }
    }

    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.banner == null) {
        CategoryDialogue.showBannerTermsDialog(context);
        offerController.fetchBannerFee();
      }
      final profileController = context.read<ProfileController>();
      final res = await profileController.getShopList();
      if (res.status == Status.COMPLETED &&
          res.data != null &&
          res.data!.isNotEmpty) {
        if (widget.banner != null) {
          try {
            selectedShopNotifier.value = res.data!.firstWhere(
              (s) => s.id == widget.banner!.shopId,
            );
          } catch (_) {
            selectedShopNotifier.value = res.data!.first;
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _razorpay?.clear();
    _iosIapService?.dispose();
    titleController.dispose();
    descriptionController.dispose();
    ctaController.dispose();
    selectedShopNotifier.dispose();
    selectedDatesNotifier.dispose();
    focusedDateNotifier.dispose();
    super.dispose();
  }

  void _closeIapLoadingIfOpen() {
    if (_isIapLoadingOpen && mounted) {
      _isIapLoadingOpen = false;
      Navigator.pop(context);
    }
  }

  Future<void> _startBannerPayment(BannerData bannerData) async {
    if (Platform.isIOS) {
      final int selectedDays = bannerData.bannerSchedule?.length ?? 0;
      if (IosIapService.productIdForDays(selectedDays) == null) {
        CustomToast.show(
          context,
          title:
              'Please select ${IosIapService.supportedDays.join(", ")} days',
          isError: true,
        );
        return;
      }
      _pendingBannerData = bannerData;
      _isIapLoadingOpen = true;
      CustomDialogues.showLoadingDialogue(context);
      await _iosIapService?.purchaseBanner(days: selectedDays);
      return;
    }

    CustomDialogues.showLoadingDialogue(context);
    final feeResponse = await offerController.payShopBannerFee(
      chargeId: offerController.bannerChargeData.data?.id ?? 1,
      shopId: bannerData.shopId ?? 0,
      bannerSchedule: bannerData.bannerSchedule ?? [],
    );
    if (!mounted) return;
    Navigator.pop(context);
    
    if (feeResponse.status == Status.COMPLETED &&
        feeResponse.data?.razorpayId != null) {
      _pendingBannerData = bannerData;
      _pendingRazorpayOrderId = feeResponse.data!.razorpayId;

      final options = {
        'key':'rzp_live_UCmY4I9VLmulu8', //'rzp_test_U9mq9xq0KrgqmT',
        'amount': (feeResponse.data!.price ?? 0) * 100,
        'order_id': feeResponse.data!.razorpayId,
        'currency': 'INR',
        'name': 'MapMan',
        'description': 'Shop Banner Fee',
        'prefill': {
          'contact': SessionManager.getMobile() ?? '',
          'email': SessionManager.getEmail() ?? '',
        },
      };
      try {
        _razorpay?.open(options);
      } catch (e) {
        CustomToast.show(context, title: e.toString(), isError: true);
      }
    } else {
      CustomToast.show(
        context,
        title: feeResponse.message ?? 'Failed to initiate payment',
        isError: true,
      );
    }
  }

  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (!mounted || _pendingBannerData == null) return;
    final bannerData = _pendingBannerData!;

    CustomDialogues.showLoadingDialogue(context);
    final verifyResponse = await offerController.verifyShopBannerFee(
      razorpayOrderId: response.orderId ?? _pendingRazorpayOrderId ?? '',
      razorpayPaymentId: response.paymentId ?? '',
      razorpaySignature: response.signature ?? '',
    );
    if (!mounted) return;

    if (verifyResponse.status != Status.COMPLETED) {
      Navigator.pop(context);
      CustomToast.show(
        context,
        title: verifyResponse.message ?? 'Payment verification failed',
        isError: true,
      );
      return;
    }

    await _submitBanner(bannerData, showLoading: false);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (!mounted) return;
    CustomToast.show(
      context,
      title: response.message ?? 'Payment failed',
      isError: true,
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (!mounted) return;
    CustomToast.show(
      context,
      title: 'External Wallet: ${response.walletName ?? ''}',
    );
  }

  Future<void> _submitBanner(
    BannerData bannerData, {
    bool showLoading = true,
  }) async {
    if (showLoading) {
      CustomDialogues.showLoadingDialogue(context);
    }
    final response = await offerController.manageBannerText(banner: bannerData);
    if (!mounted) return;
    Navigator.pop(context);

    if (response.status == Status.COMPLETED) {
      _pendingBannerData = null;
      _pendingRazorpayOrderId = null;
      offerController.getShopBanners(shopId: bannerData.shopId ?? 0);
      context.read<HomeController>().getHome();
      CustomToast.show(
        context,
        title: widget.banner != null
            ? "Banner updated successfully"
            : "Banner created successfully",
      );
      Navigator.pop(context);
    } else {
      CustomToast.show(context, title: "${response.message}", isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    offerController = context.watch<OfferController>();
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackgroundDark,
        appBar: ActionBar(title: "Make Your Own Banner"),
        body: Form(
          key: formKey,
          child: ListView(
            padding: EdgeInsets.all(15),
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.couponDarkNavy,
                      AppColors.couponOrangeStart,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.couponDarkNavy.withValues(alpha: 0.18),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: () async {
                      String? result = await context.pushNamed(
                        AppRoutes.selectBanner,
                      );

                      if (result != null) {
                        setState(() => bannerBackgroundImage = result);
                      }
                    },
                    borderRadius: BorderRadius.circular(16),
                    splashColor: Colors.white.withValues(alpha: 0.12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          // Banner Icon
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.22),
                              ),
                            ),
                            child: const Icon(
                              Icons.wallpaper_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),

                          const SizedBox(width: 14),

                          // Title and Subtitle
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                BodyTextColors(
                                  title: 'Banner Background',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),

                                const SizedBox(height: 5),

                                BodyTextColors(
                                  title: bannerBackgroundImage.isNotEmpty
                                      ? 'Banner image selected successfully'
                                      : 'Choose an attractive banner for your page',
                                  fontSize: 11,
                                  fontWeight: FontWeight.w400,
                                  color: Colors.white.withValues(alpha: 0.80),
                                ),

                                const SizedBox(height: 8),

                                // Selection Status
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      bannerBackgroundImage.isNotEmpty
                                          ? Icons.check_circle_rounded
                                          : Icons.add_photo_alternate_rounded,
                                      color: Colors.white,
                                      size: 13,
                                    ),
                                    const SizedBox(width: 5),
                                    BodyTextColors(
                                      title: bannerBackgroundImage.isNotEmpty
                                          ? 'Selected'
                                          : 'Select Image',
                                      color: AppColors.whiteText,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(width: 10),

                          // Action Indicator
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.20),
                              ),
                            ),
                            child: const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              SizedBox(height: 20),
              CustomBannerCard(
                shopName: selectedShopNotifier.value?.shopName ?? '',
                title: titleController.text,
                description: descriptionController.text,
                cta: ctaController.text,
                backgroundImage: bannerBackgroundImage,
                selectedFont: selectedFont,
                shopTextColor: _shopTextColor,
                fontColor: _fontColor,
                backgroundGradient: _backgroundGradient,
              ),
              SizedBox(height: 20),
              _buildColorSelector(
                title: "Header Color",
                selectedColor: _shopTextColor,
                onColorSelected: (c) => setState(() => _shopTextColor = c),
              ),
              SizedBox(height: 10),
              _buildColorSelector(
                title: "Font Color",
                selectedColor: _fontColor,
                onColorSelected: (c) => setState(() => _fontColor = c),
              ),
              SizedBox(height: 10),
              _buildGradientSelector(
                title: "Background Color",
                selectedGradient: _backgroundGradient,
                onGradientSelected: (g) {
                  setState(() => _backgroundGradient = g);
                },
              ),
              SizedBox(height: 20),
              ValueListenableBuilder<ShopDetailData?>(
                valueListenable: selectedShopNotifier,
                builder: (context, selectedShop, child) {
                  final profileController = context.watch<ProfileController>();
                  final items = profileController.shopListData.data ?? [];

                  ShopDetailData? validValue;

                  if (selectedShop != null && items.isNotEmpty) {
                    for (final item in items) {
                      if (item.id == selectedShop.id) {
                        validValue = item;
                        break;
                      }
                    }
                  }

                  return CustomTextFieldContainer(
                    title: "Select shop",
                    padding: EdgeInsets.symmetric(vertical: 5),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton2<ShopDetailData>(
                        isExpanded: true,
                        value: validValue,
                        isDense: true,
                        onChanged: (value) {
                          if (value != null) {
                            selectedShopNotifier.value = value;
                            setState(() {});
                          }
                        },
                        hint: BodyTextColors(
                          title: "Select shop",
                          overflow: TextOverflow.ellipsis,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.hintColor,
                        ),
                        items: items.map((item) {
                          return DropdownMenuItem<ShopDetailData>(
                            value: item,
                            child: BodyTextColors(
                              title: item.shopName ?? '',
                              overflow: TextOverflow.ellipsis,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.darkText,
                            ),
                          );
                        }).toList(),
                        buttonStyleData: const ButtonStyleData(
                          height: 45,
                          padding: EdgeInsets.zero,
                          elevation: 0,
                        ),
                        iconStyleData: const IconStyleData(
                          icon: Icon(Icons.keyboard_arrow_down_rounded),
                          iconSize: 24,
                          iconEnabledColor: AppColors.darkText,
                          iconDisabledColor: AppColors.darkText,
                        ),
                        dropdownStyleData: DropdownStyleData(
                          maxHeight: 250,
                          padding: EdgeInsets.zero,
                          offset: const Offset(0, -5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        menuItemStyleData: const MenuItemStyleData(
                          height: 45,
                          padding: EdgeInsets.symmetric(horizontal: 15),
                        ),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(height: 20),
              CustomTextField(
                title: "Header Text",
                maxLength: 20,
                controller: titleController,
                hintText: "eg.Summer sale is Live!!",
                inputAction: TextInputAction.next,
                validator: (value) {
                  if (value!.isEmpty) {
                    return "Please enter header text";
                  }
                  return null;
                },
                onFieldChanged: (value) {
                  if (mounted) setState(() => titleController.text = value);
                },
              ),
              const SizedBox(height: 20),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      isScrollControlled: true,
                      builder: (context) {
                        final fonts = [
                          "Roboto",
                          "Open Sans",
                          "Lato",
                          "Oswald",
                          "Raleway",
                          "Montserrat",
                          "Poppins",
                          "Ubuntu",
                          "Playfair Display",
                          "Merriweather",
                        ];
                        return Container(
                          height: MediaQuery.of(context).size.height * 0.55,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(24),
                              topRight: Radius.circular(24),
                            ),
                          ),
                          child: Column(
                            children: [
                              const SizedBox(height: 12),
                              Container(
                                width: 45,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: Colors.grey.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              const SizedBox(height: 16),
                              const HeaderTextBlack(
                                title: "Select Font Style",
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                              const SizedBox(height: 16),
                              Expanded(
                                child: ListView.separated(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 10,
                                  ),
                                  itemCount: fonts.length,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(height: 12),
                                  itemBuilder: (context, index) {
                                    final font = fonts[index];
                                    final isSelected = selectedFont == font;
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() => selectedFont = font);
                                        Navigator.pop(context);
                                      },
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 200,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 16,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? AppColors.primary.withValues(
                                                  alpha: 0.08,
                                                )
                                              : Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          border: Border.all(
                                            color: isSelected
                                                ? AppColors.primary
                                                : Colors.grey.withValues(
                                                    alpha: 0.2,
                                                  ),
                                            width: isSelected ? 1.5 : 1,
                                          ),
                                          boxShadow: isSelected
                                              ? [
                                                  BoxShadow(
                                                    color: AppColors.primary
                                                        .withValues(alpha: 0.1),
                                                    blurRadius: 8,
                                                    offset: const Offset(0, 4),
                                                  ),
                                                ]
                                              : [],
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              font,
                                              style: GoogleFonts.getFont(
                                                font,
                                                fontSize: 16,
                                                fontWeight: isSelected
                                                    ? FontWeight.w600
                                                    : FontWeight.w400,
                                                color: isSelected
                                                    ? AppColors.primary
                                                    : AppColors.darkText,
                                              ),
                                            ),
                                            if (isSelected)
                                              const Icon(
                                                Icons.check_circle_rounded,
                                                color: AppColors.primary,
                                                size: 22,
                                              ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.grey.shade200,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Font Preview Icon
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              'Aa',
                              style: GoogleFonts.getFont(
                                selectedFont,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 14),

                        // Font Details
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Header Font',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.darkText,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                selectedFont,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.getFont(
                                  selectedFont,
                                  fontSize: 12,
                                  color: AppColors.hintColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 10),

                        // Change Indicator
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              HeaderTextPrimary(
                                title: 'Change',
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.keyboard_arrow_right_rounded,
                                size: 16,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              CustomTextField(
                title: "Description",
                maxLength: 30,
                controller: descriptionController,
                hintText: "eg.Flat 30% off on all products ",
                inputAction: TextInputAction.next,
                validator: (value) {
                  if (value!.isEmpty) {
                    return "Please enter description";
                  }
                  return null;
                },
                onFieldChanged: (value) {
                  if (mounted) {
                    setState(() => descriptionController.text = value);
                  }
                },
              ),
              SizedBox(height: 20),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const HeaderTextBlack(
                    title: "CTA (Call to Action)",
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: const [
                      'Get it Now',
                      'Grab Now',
                      'Contact Now',
                      'Shop Now',
                    ].map((ctaOption) {
                      final bool isSelected = ctaController.text == ctaOption;
                      return GestureDetector(
                        onTap: () {
                          if (mounted) {
                            setState(() => ctaController.text = ctaOption);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.whiteText,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.couponCardBorder,
                            ),
                          ),
                          child: BodyTextColors(
                            title: ctaOption,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? AppColors.whiteText
                                : AppColors.darkText,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              SizedBox(height: 40),

              if (widget.banner == null) ...[
                ValueListenableBuilder<List<DateTime>>(
                  valueListenable: selectedDatesNotifier,
                builder: (context, selectedDates, _) {
                  final monthlyData =
                      offerController.monthlyBannersData.data ?? [];
                  return _CustomCalendarWidget(
                    fullDates: monthlyData,
                    selectedDates: selectedDates,
                    onMonthChanged: (monthStr) {
                      offerController.fetchMonthlyBanners(month: monthStr);
                    },
                    onDateTapped: (date) {
                      final dateStr = DateFormat('yyyy-MM-dd').format(date);
                      if (monthlyData.contains(dateStr)) return;

                      List<DateTime> newDates = List.from(selectedDates);
                      bool exists = false;
                      for (var d in newDates) {
                        if (DateFormat('yyyy-MM-dd').format(d) == dateStr) {
                          exists = true;
                          newDates.remove(d);
                          break;
                        }
                      }
                      if (!exists) {
                        newDates.add(date);
                      }
                      selectedDatesNotifier.value = newDates;
                      focusedDateNotifier.value = date;
                      offerController.fetchDayBanners(date: dateStr);
                    },
                  );
                },
              ),
              const SizedBox(height: 20),
              ValueListenableBuilder<DateTime?>(
                valueListenable: focusedDateNotifier,
                builder: (context, focusedDate, _) {
                  final dayData = offerController.dayBannersData.data;
                  int bookedSlots = dayData?.data?.count ?? 0;
                  int totalSlots = 6;
                  int freeSlots = totalSlots - bookedSlots;

                  return Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: AppColors.whiteText,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const BodyTextHint(
                              title: 'Selected Date',
                              fontSize: 14,
                            ),
                            const SizedBox(width: 15),
                            ValueListenableBuilder<List<DateTime>>(
                              valueListenable: selectedDatesNotifier,
                              builder: (context, selectedDates, _) {
                                if (selectedDates.isEmpty) {
                                  final String fallbackText =
                                      focusedDate != null
                                      ? DateFormat(
                                          'MMM dd, yyyy',
                                        ).format(focusedDate)
                                      : 'Today';
                                  return Expanded(
                                    child: HeaderTextBlack(
                                      title: fallbackText,
                                      textAlign: TextAlign.right,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  );
                                }
                                final sorted = List<DateTime>.from(
                                  selectedDates,
                                )..sort();
                                return Expanded(
                                  child: Wrap(
                                    alignment: WrapAlignment.end,
                                    spacing: 6,
                                    runSpacing: 6,
                                    children: sorted.map((d) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.lightWalletBg,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          border: Border.all(
                                            color: AppColors.primary.withValues(
                                              alpha: 0.25,
                                            ),
                                          ),
                                        ),
                                        child: BodyTextColors(
                                          title: DateFormat(
                                            'MMM dd, yyyy',
                                          ).format(d),
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.primary,
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const BodyTextHint(
                              title: 'Slots free',
                              fontSize: 14,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                BodyTextColors(
                                  title: '$freeSlots of $totalSlots',
                                  fontSize: 14,
                                  color: freeSlots > 0
                                      ? GenericColors.darkGreen
                                      : GenericColors.darkRed,
                                ),
                                const SizedBox(height: 5),
                                BodyTextColors(
                                  title: 'out of 6 home page banner slots',
                                  fontSize: 12,
                                  color: AppColors.darkGrey.withValues(
                                    alpha: .5,
                                  ),
                                  fontWeight: FontWeight.w300,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder<List<DateTime>>(
                valueListenable: selectedDatesNotifier,
                builder: (context, selectedDates, _) {
                  return BannerFeeSummaryCard(
                    chargeData: offerController.bannerChargeData.data,
                    isLoading:
                        offerController.bannerChargeData.status == Status.LOADING,
                    selectedDays: selectedDates.length,
                  );
                },
              ),
              ],
              const SizedBox(height: 20),

              CustomFullButton(
                title: widget.banner != null ? "Update" : "Pay Now",
                isDialogue: true,
                onTap: () async {
                  if (formKey.currentState!.validate()) {
                    final shopId = selectedShopNotifier.value?.id ?? 0;
                    if (shopId == 0) {
                      CustomToast.show(context, title: "Please select a shop");
                      return;
                    }

                    List<String> finalDatesToSend = [];
                    for (var d in selectedDatesNotifier.value) {
                      String dStr = DateFormat('yyyy-MM-dd').format(d);
                      finalDatesToSend.add(dStr);
                    }
                    if (finalDatesToSend.isEmpty && widget.banner == null) {
                      CustomToast.show(
                        context,
                        title: "Please select dates",
                        isError: true,
                      );
                      return;
                    }

                    final bannerData = BannerData(
                      shopId: shopId,
                      bannerType: "text",
                      type: widget.banner != null ? "update" : "add",
                      backgroundImage: bannerBackgroundImage,
                      headerText: titleController.text,
                      description: descriptionController.text,
                      cta: ctaController.text,
                      id: widget.banner?.id ?? 0,
                      bannerSchedule: widget.banner != null
                          ? (widget.banner!.bannerSchedule ?? [])
                          : finalDatesToSend,
                      font: selectedFont,
                      fontColor:
                          '#${(_fontColor.value & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
                      headerColor:
                          '#${(_shopTextColor.value & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
                      backgroundColor: _backgroundGradient is LinearGradient
                          ? _backgroundGradient.colors
                                .map(
                                  (c) =>
                                      '#${(c.value & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}',
                                )
                                .join(',')
                          : '#FFFFFF',
                    );
                    if (widget.banner != null) {
                      await _submitBanner(bannerData);
                    } else {
                      await _startBannerPayment(bannerData);
                    }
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

class _CustomCalendarWidget extends StatefulWidget {
  final List<String> fullDates;
  final List<DateTime> selectedDates;
  final ValueChanged<String> onMonthChanged;
  final ValueChanged<DateTime> onDateTapped;

  const _CustomCalendarWidget({
    required this.fullDates,
    required this.selectedDates,
    required this.onMonthChanged,
    required this.onDateTapped,
  });

  @override
  State<_CustomCalendarWidget> createState() => _CustomCalendarWidgetState();
}

class _CustomCalendarWidgetState extends State<_CustomCalendarWidget> {
  late DateTime _currentMonth;

  @override
  void initState() {
    super.initState();
    _currentMonth = DateTime(DateTime.now().year, DateTime.now().month);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onMonthChanged(DateFormat('yyyy-MM').format(_currentMonth));
    });
  }

  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
    });
    widget.onMonthChanged(DateFormat('yyyy-MM').format(_currentMonth));
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
    });
    widget.onMonthChanged(DateFormat('yyyy-MM').format(_currentMonth));
  }

  @override
  Widget build(BuildContext context) {
    List<String> weekDays = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
    int daysInMonth = DateTime(
      _currentMonth.year,
      _currentMonth.month + 1,
      0,
    ).day;
    int firstDayOfWeek =
        DateTime(_currentMonth.year, _currentMonth.month, 1).weekday % 7;
    String monthYear = DateFormat('MMMM yyyy').format(_currentMonth);

    DateTime now = DateTime.now();
    DateTime today = DateTime(now.year, now.month, now.day);
    DateTime maxDate = today.add(const Duration(days: 30));

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: _previousMonth,
                child: Icon(
                  Icons.arrow_back_ios,
                  size: 16,
                  color: AppColors.darkText,
                ),
              ),
              const SizedBox(width: 30),
              HeaderTextBlack(
                title: monthYear,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              const SizedBox(width: 30),
              GestureDetector(
                onTap: _nextMonth,
                child: Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: AppColors.darkText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: weekDays
                .map(
                  (day) => Expanded(
                    child: Center(
                      child: BodyTextHint(title: day, fontSize: 14),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 15),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: daysInMonth + firstDayOfWeek,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              if (index < firstDayOfWeek) {
                return const SizedBox();
              }
              int day = index - firstDayOfWeek + 1;
              String dayStr = day.toString().padLeft(2, '0');
              DateTime cellDate = DateTime(
                _currentMonth.year,
                _currentMonth.month,
                day,
              );
              bool isOutOfRange =
                  cellDate.isBefore(today) || cellDate.isAfter(maxDate);

              String cellDateStr = DateFormat('yyyy-MM-dd').format(cellDate);
              bool isFull = widget.fullDates.contains(cellDateStr);
              bool isSelected = widget.selectedDates.any(
                (d) => DateFormat('yyyy-MM-dd').format(d) == cellDateStr,
              );

              Color textColor = AppColors.lightGreyHint;
              Color bgColor = AppColors.whiteText;
              Color borderColor = GenericColors.borderGrey.withValues(
                alpha: .5,
              );

              if (!isOutOfRange) {
                if (isFull) {
                  textColor = GenericColors.darkRed;
                  bgColor = GenericColors.darkRed.withValues(alpha: .09);
                  borderColor = GenericColors.darkRed.withValues(alpha: .2);
                } else {
                  textColor = GenericColors.darkGreen;
                }
              }

              if (isSelected) {
                bgColor = AppColors.primary;
                textColor = AppColors.whiteText;
              }

              return GestureDetector(
                onTap: isOutOfRange || isFull
                    ? null
                    : () {
                        widget.onDateTapped(cellDate);
                      },
                child: Container(
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: borderColor),
                  ),
                  child: Center(
                    child: BodyTextColors(
                      title: dayStr,
                      fontSize: 12,
                      color: textColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: GenericColors.darkGreen,
                ),
              ),
              const SizedBox(width: 8),
              const BodyTextHint(title: "Slots free", fontSize: 14),
              const SizedBox(width: 20),
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: GenericColors.darkRed,
                ),
              ),
              const SizedBox(width: 8),
              const BodyTextHint(title: "Full", fontSize: 14),
            ],
          ),
        ],
      ),
    );
  }
}

class CustomBannerCard extends StatelessWidget {
  const CustomBannerCard({
    super.key,
    required this.title,
    required this.shopName,
    required this.description,
    required this.cta,
    required this.backgroundImage,
    required this.selectedFont,
    this.fontColor = Colors.white,
    this.shopTextColor = Colors.white,
    this.backgroundColor = Colors.white,
    this.backgroundGradient,
  });

  final String shopName, title, description, cta, backgroundImage, selectedFont;
  final Color fontColor, shopTextColor, backgroundColor;
  final Gradient? backgroundGradient;

  @override
  Widget build(BuildContext context) {
    final shopTitle = shopName.isNotEmpty ? shopName : "Shop name";
    final headerTitle = title.isNotEmpty ? title : "Your Header text here";
    final descriptionTitle = description.isNotEmpty
        ? description
        : "Your description goes here";
    final ctaTitle = cta.isNotEmpty ? cta : "CTA (shop now)";
    return Container(
      height: 170,
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.whiteText,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: AppColors.whiteText),
        image: backgroundImage.isNotEmpty
            ? DecorationImage(
                image: NetworkImage(backgroundImage),
                fit: BoxFit.cover,
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            shopTitle,
            style: GoogleFonts.spaceGrotesk(
              fontSize: 17,
              color: shopTextColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 20),
          Text(
            headerTitle,
            style: GoogleFonts.getFont(
              selectedFont,
              fontSize: 16,
              color: fontColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 10),
          BodyTextColors(
            title: descriptionTitle,
            fontSize: 12,
            color: fontColor,
            fontWeight: FontWeight.w300,
          ),
          Spacer(),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 15, vertical: 4),
            decoration: BoxDecoration(
              color: backgroundGradient == null ? backgroundColor : null,
              gradient: backgroundGradient,
              borderRadius: BorderRadius.circular(30),
            ),
            child: BodyTextColors(
              title: ctaTitle,
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.whiteText,
            ),
          ),
        ],
      ),
    );
  }
}

class BannerFeeSummaryCard extends StatelessWidget {
  const BannerFeeSummaryCard({
    super.key,
    required this.chargeData,
    required this.isLoading,
    required this.selectedDays,
  });

  final BannerChargeData? chargeData;
  final bool isLoading;
  final int selectedDays;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: AppColors.whiteText,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.couponCardBorder),
        ),
        child: const CustomLoadingIndicator(),
      );
    }

    if (chargeData == null) {
      return const SizedBox.shrink();
    }

    final double perDayCharge =
        double.tryParse(chargeData!.bannerCharge ?? '') ?? 0.0;
    final double gstPercent = double.tryParse(chargeData!.gst ?? '') ?? 18.0;
    final double halfGstPercent = gstPercent / 2;
    final double subTotal = perDayCharge * selectedDays;
    final double sgstAmount = subTotal * (halfGstPercent / 100);
    final double cgstAmount = subTotal * (halfGstPercent / 100);
    final double totalAmount = subTotal + sgstAmount + cgstAmount;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.whiteText,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.couponCardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const HeaderTextBlack(
                title: 'Payment Summary',
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.lightWalletBg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: BodyTextColors(
                  title: '₹${perDayCharge.toStringAsFixed(0)} / day',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 12),
          _FeeRow(
            label:
                'Banner Charge ($selectedDays ${selectedDays == 1 ? 'day' : 'days'})',
            value: '₹${subTotal.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 8),
          _FeeRow(
            label: 'SGST (${halfGstPercent.toStringAsFixed(0)}%)',
            value: '₹${sgstAmount.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 8),
          _FeeRow(
            label: 'CGST (${halfGstPercent.toStringAsFixed(0)}%)',
            value: '₹${cgstAmount.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const HeaderTextBlack(
                title: 'Total Payable',
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              HeaderTextPrimary(
                title: '₹${totalAmount.toStringAsFixed(2)}',
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeeRow extends StatelessWidget {
  const _FeeRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        BodyTextColors(
          title: label,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: AppColors.couponTextMuted,
        ),
        HeaderTextBlack(
          title: value,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ],
    );
  }
}
