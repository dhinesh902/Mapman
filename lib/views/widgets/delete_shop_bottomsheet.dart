import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mapman/controller/auth_controller.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/utils/constants/enums.dart';
import 'package:mapman/utils/constants/images.dart';
import 'package:mapman/utils/constants/text_styles.dart';
import 'package:mapman/utils/handlers/api_exception.dart';
import 'package:mapman/utils/handlers/api_response.dart';
import 'package:mapman/utils/storage/session_manager.dart';
import 'package:mapman/views/auth_screens/login.dart';
import 'package:mapman/views/widgets/custom_buttons.dart';
import 'package:mapman/views/widgets/custom_snackbar.dart';
import 'package:mapman/views/widgets/custom_textfield.dart';
import 'package:pinput/pinput.dart';
import 'package:provider/provider.dart';

class DeleteShopBottomSheet {
  static Future<dynamic> showDeleteShopBottomSheet({
    required BuildContext context,
    required VoidCallback onTap,
  }) async {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: DeleteShopBottomSheetContent(onTap: onTap),
        );
      },
    );
  }
}

class DeleteShopBottomSheetContent extends StatefulWidget {
  const DeleteShopBottomSheetContent({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  State<DeleteShopBottomSheetContent> createState() =>
      _DeleteShopBottomSheetContentState();
}

class _DeleteShopBottomSheetContentState
    extends State<DeleteShopBottomSheetContent> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    _pageController.animateToPage(
      1,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  void _previousPage() {
    _pageController.animateToPage(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.scaffoldBackgroundDark,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.darkGrey.withValues(alpha: .5),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(
              height: 430,
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (page) {
                  setState(() {});
                },
                children: [
                  MailBottom(onOtpSent: _nextPage),
                  MailOTPScreen(onBack: _previousPage, onTap: widget.onTap),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MailBottom extends StatefulWidget {
  const MailBottom({super.key, required this.onOtpSent});

  final VoidCallback onOtpSent;

  @override
  State<MailBottom> createState() => _MailBottomState();
}

class _MailBottomState extends State<MailBottom> {
  late AuthController authController;

  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _mobileFocusNode = FocusNode();

  late TextEditingController emailController;
  late TextEditingController mobileController;
  final formKey = GlobalKey<FormState>();

  bool _isMobile = true;

  @override
  void initState() {
    authController = context.read<AuthController>();
    emailController = TextEditingController();
    mobileController = TextEditingController();

    final savedMobile = SessionManager.getMobile();
    if (savedMobile != null && savedMobile.isNotEmpty) {
      mobileController.text = savedMobile;
    }
    final savedEmail = SessionManager.getEmail();
    if (savedEmail != null && savedEmail.isNotEmpty) {
      emailController.text = savedEmail;
    }

    super.initState();
  }

  @override
  void dispose() {
    emailController.dispose();
    mobileController.dispose();
    _emailFocusNode.dispose();
    _mobileFocusNode.dispose();
    super.dispose();
  }

  Future<void> sendMobileOTP() async {
    final response = await authController.sendOTP(
      phoneNumber: '91${mobileController.text.trim()}',
    );
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      CustomToast.show(context, title: '${response.data}');
      authController.setShopDeletePhone = mobileController.text.trim();
      authController.setIsDeleteViaMobile = true;
      widget.onOtpSent();
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  Future<void> sendMailOTP() async {
    final response = await authController.sendMailOTP(
      email: emailController.text.trim(),
    );
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      CustomToast.show(context, title: '${response.data}');
      authController.setShopDeleteEmail = emailController.text.trim();
      authController.setIsDeleteViaMobile = false;
      widget.onOtpSent();
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    authController = context.watch<AuthController>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      color: AppColors.scaffoldBackgroundDark,
      child: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    AppIcons.appLogoP,
                    height: 40,
                    width: 40,
                    fit: BoxFit.cover,
                  ),
                  const HeaderTextBlack(
                    title: 'MapMan',
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      height: 35,
                      width: 35,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary,
                            AppColors.primary.withValues(alpha: .6),
                          ],
                        ),
                      ),
                      child: const Icon(
                        Icons.lock_open,
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: BodyTextHint(
                        title:
                            'Are you sure you want to delete this shop? Once deleted, the shop details cannot be recovered.',
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              // Segment toggle between Mobile and Email
              Container(
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0XFFEFF3FD),
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (!_isMobile) {
                            setState(() {
                              _isMobile = true;
                            });
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: _isMobile
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Mobile Number',
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: _isMobile
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: _isMobile
                                  ? Colors.white
                                  : AppColors.darkText,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (_isMobile) {
                            setState(() {
                              _isMobile = false;
                            });
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: !_isMobile
                                ? AppColors.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'Email',
                            style: GoogleFonts.outfit(
                              fontSize: 13,
                              fontWeight: !_isMobile
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: !_isMobile
                                  ? Colors.white
                                  : AppColors.darkText,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              if (_isMobile)
                CustomMobileNumberTextField(
                  controller: mobileController,
                  textInputType: TextInputType.phone,
                  maxLength: 10,
                  focusNode: _mobileFocusNode,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  prefixWidget: SvgPicture.asset(AppIcons.mobile),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter mobile number";
                    }
                    if (value.length != 10) {
                      return "Please enter 10 digit mobile number";
                    }
                    return null;
                  },
                )
              else
                CustomTextField(
                  controller: emailController,
                  inputType: TextInputType.emailAddress,
                  title: 'Email',
                  hintText: 'Enter your registered email address',
                  inputAction: TextInputAction.done,
                  focusNode: _emailFocusNode,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Please enter email id";
                    }
                    return null;
                  },
                ),
              const SizedBox(height: 35),
              Center(
                child: authController.apiResponse.status == Status.LOADING
                    ? const ButtonProgressBar(isLogin: true)
                    : AuthButton(
                        title: 'Get OTP',
                        onTap: () async {
                          if (formKey.currentState!.validate()) {
                            if (_isMobile) {
                              await sendMobileOTP();
                            } else {
                              await sendMailOTP();
                            }
                          }
                        },
                      ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class MailOTPScreen extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onTap;

  const MailOTPScreen({super.key, required this.onBack, required this.onTap});

  @override
  State<MailOTPScreen> createState() => _MailOTPScreenState();
}

class _MailOTPScreenState extends State<MailOTPScreen> {
  late AuthController authController;
  final formKey = GlobalKey<FormState>();
  late TextEditingController otpController;

  Timer? _timer;
  int _remainingTime = 60;

  @override
  void initState() {
    authController = context.read<AuthController>();
    otpController = TextEditingController();
    startTimer();
    super.initState();
  }

  @override
  void dispose() {
    _timer?.cancel();
    otpController.dispose();
    super.dispose();
  }

  void startTimer() {
    _timer?.cancel();
    _remainingTime = 60;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      if (_remainingTime > 0) {
        setState(() {
          _remainingTime--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  final defaultPinTheme = PinTheme(
    width: 50,
    height: 50,
    textStyle: GoogleFonts.outfit(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppColors.darkText,
    ),
    decoration: BoxDecoration(
      border: Border.all(color: GenericColors.borderGrey, width: 1),
      shape: BoxShape.circle,
    ),
  );

  Future<void> verifyOTP() async {
    final otpText = otpController.text.trim();
    if (otpText.isEmpty || int.tryParse(otpText) == null) {
      ExceptionHandler.handleUiException(
        context: context,
        status: Status.ERROR,
        message: "Invalid OTP",
      );
      return;
    }

    final ApiResponse response;
    if (authController.isDeleteViaMobile) {
      response = await authController.verifyOTP(
        phoneNumber: '91${authController.shopDeletePhone}',
        otp: int.parse(otpText),
      );
    } else {
      response = await authController.verifyEmailOtp(
        email: authController.shopDeleteEmail,
        otp: int.parse(otpText),
      );
    }

    if (!mounted) return;
    if (response.status != Status.COMPLETED) {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
      return;
    }
    Navigator.of(context).pop();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    authController = context.watch<AuthController>();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      color: AppColors.scaffoldBackgroundDark,
      child: Form(
        key: formKey,
        child: Column(
          children: [
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: widget.onBack,
                  child: Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: AppColors.scaffoldBackground,
                    ),
                    child: Center(
                      child: SvgPicture.asset(
                        AppIcons.arrowBack,
                        height: 20,
                        width: 20,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 30),
                const HeaderTextBlack(
                  title: 'Enter Otp Code',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ],
            ),
            const SizedBox(height: 30),
            Pinput(
              length: 6,
              controller: otpController,
              autofocus: true,
              autofillHints: const [AutofillHints.oneTimeCode],
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              defaultPinTheme: defaultPinTheme.copyWith(
                decoration: defaultPinTheme.decoration!.copyWith(
                  border: Border.all(color: GenericColors.borderGrey),
                ),
              ),
              hapticFeedbackType: HapticFeedbackType.lightImpact,
              focusedPinTheme: defaultPinTheme.copyWith(
                decoration: defaultPinTheme.decoration!.copyWith(
                  border: Border.all(color: AppColors.primary, width: 1),
                ),
              ),
              preFilledWidget: SvgPicture.asset(AppIcons.pinput),
              errorTextStyle: AppTextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w300,
                color: Colors.red.shade700,
              ).textStyle,
              onCompleted: (pin) {
                if (formKey.currentState!.validate()) {
                  verifyOTP();
                }
              },
              onChanged: (value) {},
              onSubmitted: (value) {},
              validator: (value) {
                if (value!.isEmpty) {
                  return 'Please enter OTP';
                } else if (value.length != 6) {
                  return 'Please enter 6 digit OTP';
                }
                return null;
              },
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                const SizedBox(width: 10),
                BodyTextColors(
                  title: '00:${_remainingTime.toString().padLeft(2, '0')}',
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: GenericColors.darkRed,
                ),
                const Spacer(),
                InkWell(
                  onTap: _remainingTime == 0
                      ? () async {
                          final ApiResponse response;
                          if (authController.isDeleteViaMobile) {
                            response = await authController.sendOTP(
                              phoneNumber:
                                  '91${authController.shopDeletePhone}',
                            );
                          } else {
                            response = await authController.sendMailOTP(
                              email: authController.shopDeleteEmail,
                            );
                          }
                          if (!context.mounted) return;
                          if (response.status == Status.COMPLETED) {
                            CustomToast.show(
                              context,
                              title: '${response.data}',
                            );
                            startTimer();
                          } else {
                            ExceptionHandler.handleUiException(
                              context: context,
                              status: response.status,
                              message: response.message,
                            );
                          }
                        }
                      : null,
                  child: BodyTextColors(
                    title: "Resend",
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    textDecoration: TextDecoration.underline,
                    decorationColor: _remainingTime == 0
                        ? AppColors.primary
                        : AppColors.darkGrey,
                    color: _remainingTime == 0
                        ? AppColors.primary
                        : AppColors.darkGrey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Center(
              child: authController.verifyOTPResponse.status == Status.LOADING
                  ? const ButtonProgressBar(isLogin: true)
                  : AuthButton(
                      title: 'Proceed',
                      onTap: () async {
                        if (formKey.currentState!.validate()) {
                          await verifyOTP();
                        }
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
