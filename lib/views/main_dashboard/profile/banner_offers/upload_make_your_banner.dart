import 'dart:io';
import 'dart:ui';
import 'dart:math' as math;
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mapman/controller/home_controller.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/utils/constants/images.dart';
import 'package:mapman/utils/constants/text_styles.dart';
import 'package:mapman/views/widgets/action_bar.dart';
import 'package:mapman/views/widgets/custom_buttons.dart';
import 'package:mapman/views/widgets/custom_image.dart';
import 'package:mapman/views/widgets/custom_safearea.dart';
import 'package:mapman/views/widgets/custom_snackbar.dart';
import 'package:provider/provider.dart';
import 'package:mapman/controller/offer_controller.dart';
import 'package:mapman/model/offers_model.dart';
import 'package:mapman/utils/constants/enums.dart';
import 'package:mapman/controller/profile_controller.dart';
import 'package:mapman/model/shop_detail_model.dart';
import 'package:mapman/routes/api_routes.dart';
import 'package:mapman/service/ios_iap_service.dart';
import 'package:mapman/utils/storage/session_manager.dart';
import 'package:mapman/views/main_dashboard/profile/banner_offers/create_make_your_banner.dart';
import 'package:mapman/views/widgets/custom_dialogues.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'dart:ui' as ui;

class UploadMakeYourBanner extends StatefulWidget {
  final BannerData? banner;

  const UploadMakeYourBanner({super.key, this.banner});

  @override
  State<UploadMakeYourBanner> createState() => _UploadMakeYourBannerState();
}

class _UploadMakeYourBannerState extends State<UploadMakeYourBanner> {
  final ValueNotifier<File?> profileImageNotifier = ValueNotifier(null);
  final ValueNotifier<bool> proceedToPaymentNotifier = ValueNotifier(false);
  final ValueNotifier<ShopDetailData?> selectedShopNotifier = ValueNotifier(
    null,
  );
  final ValueNotifier<List<DateTime>> selectedDatesNotifier = ValueNotifier([]);
  final ValueNotifier<DateTime?> focusedDateNotifier = ValueNotifier(null);
  late OfferController offerController;
  late ProfileController profileController;
  Razorpay? _razorpay;
  IosIapService? _iosIapService;
  BannerData? _pendingBannerData;
  String? _pendingRazorpayOrderId;
  bool _isIapLoadingOpen = false;

  @override
  void initState() {
    super.initState();
    offerController = context.read<OfferController>();
    profileController = context.read<ProfileController>();
    if (Platform.isIOS) {
      _iosIapService = IosIapService()
        ..initialize(
          onPurchased: (_) async {
            if (!mounted) return;
            _closeIapLoadingIfOpen();
            final bannerData = _pendingBannerData;
            if (bannerData != null) {
              await _submitImageBanner(bannerData);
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
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.banner == null) {
        CategoryDialogue.showBannerTermsDialog(context);
        offerController.fetchBannerFee();
      }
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
    profileImageNotifier.dispose();
    proceedToPaymentNotifier.dispose();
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
        'key': 'rzp_live_UCmY4I9VLmulu8', //'rzp_test_U9mq9xq0KrgqmT',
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

    final bannerResponse = await offerController.manageBannerImage(
      banner: bannerData,
    );
    if (!mounted) return;
    Navigator.pop(context);

    if (bannerResponse.status == Status.COMPLETED) {
      _pendingBannerData = null;
      _pendingRazorpayOrderId = null;
      context.read<HomeController>().getHome();
      offerController.getShopBanners(shopId: bannerData.shopId ?? 0);

      CustomToast.show(
        context,
        title: widget.banner != null
            ? "Banner updated successfully"
            : "Banner created successfully",
      );
      Navigator.pop(context);
      if (widget.banner == null) {
        Navigator.pop(context);
      }
    } else {
      CustomToast.show(
        context,
        title: bannerResponse.message ?? "",
        isError: true,
      );
    }
  }

  Future<void> _submitImageBanner(BannerData bannerData) async {
    final bannerResponse = await offerController.manageBannerImage(
      banner: bannerData,
    );
    if (!mounted) return;

    if (bannerResponse.status == Status.COMPLETED) {
      _pendingBannerData = null;
      _pendingRazorpayOrderId = null;
      context.read<HomeController>().getHome();
      offerController.getShopBanners(shopId: bannerData.shopId ?? 0);

      CustomToast.show(
        context,
        title: widget.banner != null
            ? "Banner updated successfully"
            : "Banner created successfully",
      );
      Navigator.pop(context);
      if (widget.banner == null) {
        Navigator.pop(context);
      }
    } else {
      CustomToast.show(
        context,
        title: bannerResponse.message ?? "",
        isError: true,
      );
    }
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

  @override
  Widget build(BuildContext context) {
    offerController = context.watch<OfferController>();
    profileController = context.watch<ProfileController>();
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackgroundDark,
        appBar: ActionBar(title: "Make Your Own Banner"),
        body: ValueListenableBuilder(
          valueListenable: proceedToPaymentNotifier,
          builder: (context, proceed, _) {
            return ValueListenableBuilder(
              valueListenable: profileImageNotifier,
              builder: (context, image, _) {
                return ValueListenableBuilder<ShopDetailData?>(
                  valueListenable: selectedShopNotifier,
                  builder: (context, selectedShop, _) {
                    return ListView(
                      padding: const EdgeInsets.all(15),
                      children: [
                        const SizedBox(height: 20),
                        GestureDetector(
                          onTap: () {
                            _pickImage(ImageSource.gallery);
                          },
                          child: GradientDashedBorderContainer(
                            borderRadius: 10,
                            strokeWidth: 2,
                            dashLength: 8,
                            dashGap: 4,
                            gradient: const LinearGradient(
                              colors: [
                                GenericColors.darkGreen,
                                GenericColors.darkYellow,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            child: Container(
                              height: 210,
                              padding: const EdgeInsets.all(1),
                              clipBehavior: Clip.hardEdge,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: image != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.file(
                                        File(image.path),
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : (widget.banner?.image != null &&
                                        widget.banner!.image
                                            .toString()
                                            .isNotEmpty)
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: CustomNetworkImage(
                                        imageUrl:
                                            widget.banner!.image
                                                .toString()
                                                .startsWith('https')
                                            ? widget.banner!.image.toString()
                                            : '${ApiRoutes.baseUrl}${widget.banner!.image}',
                                        boxFit: BoxFit.cover,
                                      ),
                                    )
                                  : Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Image.asset(
                                          AppIcons.galleryP,
                                          height: 52,
                                          width: 52,
                                        ),
                                        const SizedBox(height: 10),
                                        HeaderTextPrimary(
                                          title: "Tap to Upload an Image",
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        const SizedBox(height: 10),
                                        BodyTextHint(
                                          title: "Only 2:1 images are allowed",
                                          fontSize: 12,
                                          fontWeight: FontWeight.w300,
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        if (!proceed &&
                            (image != null ||
                                widget.banner?.image != null)) ...[
                          GestureDetector(
                            onTap: () => profileImageNotifier.value = null,
                            child: Container(
                              height: 42,
                              decoration: BoxDecoration(
                                color: AppColors.scaffoldBackgroundDark,
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: AppColors.lightGreyHint,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    AppIcons.exchange,
                                    height: 24,
                                    width: 24,
                                  ),
                                  const SizedBox(width: 10),
                                  HeaderTextBlack(
                                    title: "Change Image",
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

                        if (!proceed)
                          Builder(
                            builder: (context) {
                              final items =
                                  profileController.shopListData.data ?? [];

                              ShopDetailData? validValue;
                              if (selectedShop != null) {
                                if (items.contains(selectedShop)) {
                                  validValue = selectedShop;
                                } else {
                                  try {
                                    validValue = items.firstWhere(
                                      (e) => e.id == selectedShop.id,
                                    );
                                  } catch (_) {}
                                }
                              }

                              return Container(
                                margin: const EdgeInsets.only(bottom: 20),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.scaffoldBackgroundDark,
                                  borderRadius: BorderRadius.circular(5),
                                  border: Border.all(
                                    color: AppColors.lightGreyHint,
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<ShopDetailData>(
                                    isExpanded: true,
                                    hint: HeaderTextBlack(
                                      title:
                                          profileController
                                                  .shopListData
                                                  .status ==
                                              Status.LOADING
                                          ? "Loading shops..."
                                          : "Select Shop",
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                    ),
                                    dropdownColor:
                                        AppColors.scaffoldBackgroundDark,
                                    value: validValue,
                                    items: items.map((shop) {
                                      return DropdownMenuItem(
                                        value: shop,
                                        child: HeaderTextBlack(
                                          title:
                                              shop.shopName ?? "Unknown Shop",
                                          fontSize: 14,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      selectedShopNotifier.value = value;
                                    },
                                  ),
                                ),
                              );
                            },
                          ),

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
                                  offerController.fetchMonthlyBanners(
                                    month: monthStr,
                                  );
                                },
                                onDateTapped: (date) {
                                  final dateStr = DateFormat(
                                    'yyyy-MM-dd',
                                  ).format(date);
                                  if (monthlyData.contains(dateStr)) return;

                                  List<DateTime> newDates = List.from(
                                    selectedDates,
                                  );
                                  bool exists = false;
                                  for (var d in newDates) {
                                    if (DateFormat('yyyy-MM-dd').format(d) ==
                                        dateStr) {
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
                                  offerController.fetchDayBanners(
                                    date: dateStr,
                                  );
                                },
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          ValueListenableBuilder<DateTime?>(
                            valueListenable: focusedDateNotifier,
                            builder: (context, focusedDate, _) {
                              final dayData =
                                  offerController.dayBannersData.data;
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const BodyTextHint(
                                          title: 'Selected Date',
                                          fontSize: 14,
                                        ),
                                        const SizedBox(width: 15),
                                        ValueListenableBuilder<List<DateTime>>(
                                          valueListenable:
                                              selectedDatesNotifier,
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
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 10,
                                                          vertical: 5,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: AppColors
                                                          .lightWalletBg,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                      border: Border.all(
                                                        color: AppColors.primary
                                                            .withValues(
                                                              alpha: 0.25,
                                                            ),
                                                      ),
                                                    ),
                                                    child: BodyTextColors(
                                                      title: DateFormat(
                                                        'MMM dd, yyyy',
                                                      ).format(d),
                                                      fontSize: 11.5,
                                                      fontWeight:
                                                          FontWeight.w600,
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
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const BodyTextHint(
                                          title: 'Slots free',
                                          fontSize: 14,
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            BodyTextColors(
                                              title:
                                                  '$freeSlots of $totalSlots',
                                              fontSize: 14,
                                              color: freeSlots > 0
                                                  ? GenericColors.darkGreen
                                                  : GenericColors.darkRed,
                                            ),
                                            const SizedBox(height: 5),
                                            BodyTextColors(
                                              title:
                                                  'out of 6 home page banner slots',
                                              fontSize: 12,
                                              color: AppColors.darkGrey
                                                  .withValues(alpha: .5),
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
                                chargeData:
                                    offerController.bannerChargeData.data,
                                isLoading:
                                    offerController.bannerChargeData.status ==
                                    Status.LOADING,
                                selectedDays: selectedDates.length,
                              );
                            },
                          ),
                        ],
                        const SizedBox(height: 20),

                        offerController.apiResponse.status == Status.LOADING
                            ? ButtonProgressBar()
                            : CustomFullButton(
                                title: widget.banner != null
                                    ? "Update"
                                    : "Pay now",
                                color:
                                    ((image != null || widget.banner != null) &&
                                        selectedShopNotifier.value != null &&
                                        (widget.banner != null ||
                                            selectedDatesNotifier
                                                .value
                                                .isNotEmpty))
                                    ? AppColors.primary
                                    : AppColors.bgGrey,
                                isDialogue: true,
                                onTap:
                                    ((image == null && widget.banner == null) ||
                                        selectedShopNotifier.value == null ||
                                        (widget.banner == null &&
                                            selectedDatesNotifier
                                                .value
                                                .isEmpty))
                                    ? () {}
                                    : () async {
                                        if (image == null &&
                                            widget.banner == null) {
                                          CustomToast.show(
                                            context,
                                            title: "Please upload an image",
                                            isError: true,
                                          );
                                          return;
                                        } else if (selectedShopNotifier.value ==
                                            null) {
                                          CustomToast.show(
                                            context,
                                            title: "Please select a shop",
                                            isError: true,
                                          );
                                          return;
                                        }
                                        if (widget.banner != null) {
                                          final bannerData = BannerData(
                                            image: image,
                                            type: "update",
                                            bannerType: "image",
                                            shopId:
                                                selectedShopNotifier.value!.id,
                                            id: widget.banner?.id ?? 0,
                                            bannerSchedule:
                                                widget.banner?.bannerSchedule ??
                                                [],
                                          );
                                          await _submitImageBanner(bannerData);
                                          return;
                                        }
                                        List<String> finalDatesToSend = [];
                                        for (var d
                                            in selectedDatesNotifier.value) {
                                          String dStr = DateFormat(
                                            'yyyy-MM-dd',
                                          ).format(d);
                                          finalDatesToSend.add(dStr);
                                        }
                                        if (finalDatesToSend.isEmpty) {
                                          CustomToast.show(
                                            context,
                                            title: "Please select dates",
                                            isError: true,
                                          );
                                          return;
                                        }
                                        final bannerData = BannerData(
                                          image: image,
                                          type: "add",
                                          bannerType: "image",
                                          shopId:
                                              selectedShopNotifier.value!.id,
                                          id: 0,
                                          bannerSchedule: finalDatesToSend,
                                        );
                                        await _startBannerPayment(bannerData);
                                      },
                              ),
                      ],
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    try {
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        final ui.Image decodedImage = await decodeImageFromList(bytes);

        final int width = decodedImage.width;
        final int height = decodedImage.height;

        final double aspectRatio = width / height;

        const double targetRatio = 2.0;
        const double tolerance = 0.05;

        final bool isTwoToOne = (aspectRatio - targetRatio).abs() <= tolerance;

        if (isTwoToOne) {
          debugPrint('Valid 2:1 image! ($width x $height)');
          profileImageNotifier.value = File(pickedFile.path);
        } else {
          if (!mounted) return;
          CustomToast.show(
            context,
            title:
                'Invalid ratio: ${aspectRatio.toStringAsFixed(2)}. Expected 2:1.',
            isError: true,
          );
        }
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }
}

class GradientDashedBorderContainer extends StatelessWidget {
  final Widget child;
  final Gradient gradient;
  final double strokeWidth;
  final double dashLength;
  final double dashGap;
  final double borderRadius;

  const GradientDashedBorderContainer({
    super.key,
    required this.child,
    required this.gradient,
    this.strokeWidth = 2.0,
    this.dashLength = 5.0,
    this.dashGap = 3.0,
    this.borderRadius = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _GradientDashedBorderPainter(
        gradient: gradient,
        strokeWidth: strokeWidth,
        dashLength: dashLength,
        dashGap: dashGap,
        borderRadius: borderRadius,
      ),
      child: child,
    );
  }
}

class _GradientDashedBorderPainter extends CustomPainter {
  final Gradient gradient;
  final double strokeWidth;
  final double dashLength;
  final double dashGap;
  final double borderRadius;

  _GradientDashedBorderPainter({
    required this.gradient,
    required this.strokeWidth,
    required this.dashLength,
    required this.dashGap,
    required this.borderRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;

    // Create the paint object with gradient shader
    final Paint paint = Paint()
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..shader = gradient.createShader(rect);

    // Create the base path (rectangle or rounded rectangle)
    final Path basePath = Path();
    if (borderRadius > 0) {
      basePath.addRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(borderRadius)),
      );
    } else {
      basePath.addRect(rect);
    }

    // Convert the solid path into a dashed path
    final Path dashedPath = _createDashedPath(basePath, dashLength, dashGap);

    canvas.drawPath(dashedPath, paint);
  }

  Path _createDashedPath(Path source, double dashWidth, double dashGap) {
    final Path dest = Path();
    for (final PathMetric metric in source.computeMetrics()) {
      double distance = 0.0;
      bool draw = true;
      while (distance < metric.length) {
        final double len = draw ? dashWidth : dashGap;
        if (draw) {
          dest.addPath(
            metric.extractPath(
              distance,
              math.min(distance + len, metric.length),
            ),
            Offset.zero,
          );
        }
        distance += len;
        draw = !draw;
      }
    }
    return dest;
  }

  @override
  bool shouldRepaint(_GradientDashedBorderPainter oldDelegate) {
    return oldDelegate.gradient != gradient ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashLength != dashLength ||
        oldDelegate.dashGap != dashGap ||
        oldDelegate.borderRadius != borderRadius;
  }
}

class CustomRowWidget extends StatelessWidget {
  const CustomRowWidget({
    super.key,
    required this.headerChild,
    required this.valueChild,
  });

  final Widget headerChild;
  final Widget valueChild;

  @override
  Widget build(BuildContext context) {
    return Row(children: [headerChild, Spacer(), valueChild]);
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
