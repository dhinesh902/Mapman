import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:mapman/controller/auth_controller.dart';
import 'package:mapman/controller/home_controller.dart';
import 'package:mapman/routes/app_routes.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/utils/constants/enums.dart';
import 'package:mapman/utils/constants/images.dart';
import 'package:mapman/utils/constants/text_styles.dart';
import 'package:mapman/utils/handlers/api_exception.dart';
import 'package:mapman/utils/storage/session_manager.dart';
import 'package:mapman/views/widgets/custom_buttons.dart';
import 'package:mapman/views/widgets/custom_containers.dart';
import 'package:mapman/views/widgets/custom_snackbar.dart';
import 'package:mapman/views/widgets/custom_textfield.dart';
import 'package:provider/provider.dart';

class CustomDialogues {
  static Future<void> showLoadingDialogue(BuildContext context) async {
    return showDialog(
      context: context,
      useRootNavigator: false,
      barrierDismissible: false,
      builder: (context) {
        if (Platform.isIOS) {
          return CupertinoAlertDialog(
            content: CupertinoActivityIndicator(
              radius: 15,
              color: AppColors.primary,
            ),
          );
        } else {
          return PopScope(
            canPop: false,
            child: Dialog(
              backgroundColor: Colors.transparent,
              child: ButtonProgressBar(),
            ),
          );
        }
      },
    );
  }

  Future showLogoutDialog(
    BuildContext context, {
    required String title,
    required bool isDeleteAccount,
  }) {
    if (Platform.isIOS) {
      return showCupertinoDialog(
        context: context,
        builder: (ctx) {
          return CupertinoAlertDialog(
            content: Column(
              children: [
                SizedBox(height: 10),
                Center(
                  child: Image.asset(
                    AppIcons.logoutImgP,
                    height: 90,
                    width: 90,
                  ),
                ),
                SizedBox(height: 20),
                HeaderTextBlack(
                  title: title,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 10),
                BodyTextHint(
                  title: 'Are you sure you want to close your current profile?',
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(ctx),
                child: BodyTextColors(
                  title: "Not Now",
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkGrey,
                ),
              ),
              CupertinoDialogAction(
                isDestructiveAction: true,
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  CustomDialogues.showLoadingDialogue(context);
                  try {
                    if (isDeleteAccount) {
                      await context.read<AuthController>().deleteAccount();
                    } else {
                      await context.read<AuthController>().logout();
                    }
                    SessionManager.clearSession();
                    if (!context.mounted) return;
                  } finally {
                    Navigator.of(context).pop();
                    Future.microtask(() {
                      if (!context.mounted) return;
                      context.goNamed(AppRoutes.login);
                    });
                  }
                },
                child: BodyTextColors(
                  title: isDeleteAccount ? 'Delete' : "Logout",
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: GenericColors.darkRed,
                ),
              ),
            ],
          );
        },
      );
    }

    return showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: AppColors.scaffoldBackground,
          child: Container(
            width: double.maxFinite,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 10),
                Center(
                  child: Image.asset(
                    AppIcons.logoutImgP,
                    height: 130,
                    width: 130,
                  ),
                ),
                SizedBox(height: 20),
                HeaderTextBlack(
                  title: title,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 10),
                BodyTextHint(
                  title: 'Are you sure you want to close your current profile?',
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: CustomOutlineButton(
                        title: 'Not Now',
                        onTap: () {
                          Navigator.pop(ctx);
                        },
                      ),
                    ),
                    SizedBox(width: 15),
                    Expanded(
                      child: CustomFullButton(
                        title: isDeleteAccount ? 'Delete' : 'Logout',
                        isDialogue: true,
                        color: GenericColors.darkRed,
                        onTap: () async {
                          Navigator.of(ctx).pop();
                          CustomDialogues.showLoadingDialogue(context);
                          try {
                            if (isDeleteAccount) {
                              await context
                                  .read<AuthController>()
                                  .deleteAccount();
                            } else {
                              await context.read<AuthController>().logout();
                            }
                            SessionManager.clearSession();
                            if (!context.mounted) return;
                          } finally {
                            Navigator.of(context).pop();
                            Future.microtask(() {
                              if (!context.mounted) return;
                              context.goNamed(AppRoutes.login);
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future showDeleteConfirmDialog(
    BuildContext context, {
    String title = 'Delete Shop Detail',
    String body = 'Are you sure you want to delete this shop detail?',
    required VoidCallback onTap,
  }) {
    if (Platform.isIOS) {
      return showCupertinoDialog(
        context: context,
        builder: (ctx) {
          return CupertinoAlertDialog(
            content: Column(
              children: [
                SizedBox(height: 10),
                Center(
                  child: Image.asset(
                    AppIcons.logoutImgP,
                    height: 90,
                    width: 90,
                  ),
                ),
                SizedBox(height: 20),
                HeaderTextBlack(
                  title: title,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 10),
                BodyTextHint(
                  title: body,
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(context),
                child: BodyTextColors(
                  title: "Not Now",
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.darkGrey,
                ),
              ),
              CupertinoDialogAction(
                isDestructiveAction: true,
                onPressed: () async {
                  Navigator.of(ctx).pop();
                  onTap();
                },
                child: BodyTextColors(
                  title: "Confirm",
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: GenericColors.darkRed,
                ),
              ),
            ],
          );
        },
      );
    }

    return showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: AppColors.scaffoldBackground,
          child: Container(
            width: double.maxFinite,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 10),
                Center(
                  child: Image.asset(
                    AppIcons.logoutImgP,
                    height: 130,
                    width: 130,
                  ),
                ),
                SizedBox(height: 20),
                HeaderTextBlack(
                  title: title,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 10),
                BodyTextHint(
                  title: body,
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: CustomOutlineButton(
                        title: 'Not Now',
                        onTap: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    SizedBox(width: 15),
                    Expanded(
                      child: CustomFullButton(
                        title: 'Confirm',
                        isDialogue: true,
                        color: GenericColors.darkRed,
                        onTap: () async {
                          Navigator.of(ctx).pop();
                          onTap();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future showReportSuccessConfirmDialog(BuildContext context) {
    Future.delayed(const Duration(milliseconds: 1550), () {
      if (context.mounted) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }
    });
    if (Platform.isIOS) {
      return showCupertinoDialog(
        context: context,
        builder: (ctx) {
          return CupertinoAlertDialog(
            content: Column(
              children: [
                SizedBox(height: 10),
                Center(
                  child: Image.asset(
                    AppIcons.checkSuccessP,
                    height: 70,
                    width: 70,
                  ),
                ),
                SizedBox(height: 20),
                HeaderTextBlack(
                  title: 'Your report will be submitted',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 10),
                BodyTextHint(
                  title: 'We review all reports within 24–48 hours.',
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      );
    }

    return showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: AppColors.scaffoldBackground,
          child: Container(
            width: double.maxFinite,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 10),
                Center(
                  child: Image.asset(
                    AppIcons.checkSuccessP,
                    height: 90,
                    width: 90,
                  ),
                ),
                SizedBox(height: 20),
                HeaderTextBlack(
                  title: 'Your report will be submitted',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 10),
                BodyTextHint(
                  title: 'We review all reports within 24–48 hours.',
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future showSuccessDialog(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    Future.delayed(const Duration(milliseconds: 1550), () {
      if (context.mounted) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }
    });

    if (Platform.isIOS) {
      return showCupertinoDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return CupertinoAlertDialog(
            content: Column(
              children: [
                SizedBox(height: 10),
                Center(
                  child: Lottie.asset(
                    AppAnimations.success,
                    height: 60,
                    width: 60,
                  ),
                ),
                SizedBox(height: 20),
                HeaderTextBlack(
                  title: title,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 10),
                BodyTextHint(
                  title: body,
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      );
    }

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: AppColors.scaffoldBackground,
          child: Container(
            width: double.maxFinite,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 10),
                Center(
                  child: Lottie.asset(
                    AppAnimations.success,
                    height: 80,
                    width: 80,
                  ),
                ),
                SizedBox(height: 20),
                HeaderTextBlack(
                  title: title,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 10),
                BodyTextHint(
                  title: body,
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future showDeleteDialog(
    BuildContext context, {
    String body = 'Video Permanently deleted by you',
  }) {
    BuildContext? dialogContext;
    Future.delayed(const Duration(milliseconds: 1550), () {
      if (dialogContext != null && dialogContext!.mounted) {
        Navigator.of(dialogContext!).pop();
      }
    });
    if (Platform.isIOS) {
      return showCupertinoDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) {
          dialogContext = ctx;
          return CupertinoAlertDialog(
            content: Column(
              children: [
                SizedBox(height: 10),
                Center(
                  child: Image.asset(AppIcons.trashP, height: 40, width: 40),
                ),
                SizedBox(height: 20),
                HeaderTextBlack(
                  title: 'Deleted Successfully!!',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 10),
                BodyTextHint(
                  title: body,
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      );
    }

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        dialogContext = ctx;
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: AppColors.scaffoldBackground,
          child: Container(
            width: double.maxFinite,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 10),
                Center(
                  child: Image.asset(AppIcons.trashP, height: 40, width: 40),
                ),
                SizedBox(height: 20),
                HeaderTextBlack(
                  title: 'Deleted Successfully!!',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 10),
                BodyTextHint(
                  title: body,
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Future showPaymentSuccessDialog(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    Future.delayed(const Duration(milliseconds: 1550), () {
      if (context.mounted) {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }
    });

    if (Platform.isIOS) {
      return showCupertinoDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return CupertinoAlertDialog(
            content: Column(
              children: [
                SizedBox(height: 10),
                Center(
                  child: Lottie.asset(
                    AppAnimations.success,
                    height: 60,
                    width: 60,
                  ),
                ),
                SizedBox(height: 20),
                HeaderTextBlack(
                  title: title,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 10),
                BodyTextHint(
                  title: body,
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      );
    }

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: AppColors.scaffoldBackground,
          child: Container(
            width: double.maxFinite,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 10),
                Center(
                  child: Lottie.asset(
                    AppAnimations.success,
                    height: 80,
                    width: 80,
                  ),
                ),
                SizedBox(height: 20),
                HeaderTextBlack(
                  title: title,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                SizedBox(height: 10),
                BodyTextHint(
                  title: body,
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<dynamic> showRatingDialog(BuildContext context) {
    if (Platform.isIOS) {
      return showCupertinoDialog(
        context: context,
        builder: (_) {
          return CupertinoAlertDialog(content: _RatingDialogContent());
        },
      );
    } else {
      return showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
            child: _RatingDialogContent(),
          );
        },
      );
    }
  }

  Future<dynamic> showUpdateReviewDialogue(
    BuildContext context, {
    required VoidCallback onTap,
  }) async {
    if (Platform.isIOS) {
      return showCupertinoDialog(
        context: context,
        builder: (context) {
          return CupertinoAlertDialog(
            title: Column(
              children: [
                Image.asset(
                  AppIcons.updateChangeP,
                  fit: BoxFit.cover,
                  height: 80,
                  width: 80,
                ),
                const SizedBox(height: 10),
                HeaderTextBlack(
                  title: 'Update Changes',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),
            content: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Center(
                child: BodyTextHint(
                  title: 'Are you sure you want to save these changes?',
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            actions: [
              CupertinoDialogAction(
                isDefaultAction: true,
                onPressed: () {
                  Navigator.pop(context);
                  context.pop();
                },
                child: BodyTextHint(
                  title: 'Cancel',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              CupertinoDialogAction(
                isDefaultAction: true,
                onPressed: () async {},
                child: BodyTextColors(
                  title: 'Save changes',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.primary,
                ),
              ),
            ],
          );
        },
      );
    } else {
      return showDialog(
        context: context,
        builder: (context) {
          return Dialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Container(
              width: double.maxFinite,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBackground,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Center(
                    child: Image.asset(
                      AppIcons.updateChangeP,
                      height: 130,
                      width: 130,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(height: 20),
                  HeaderTextBlack(
                    title: 'Update Changes',
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 10),
                  BodyTextHint(
                    title: 'Are you sure you want to save these changes?',
                    fontSize: 14,
                    fontWeight: FontWeight.w300,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: CustomOutlineButton(
                          title: 'Not Now',
                          onTap: () {
                            Navigator.pop(context);
                            context.pop();
                          },
                        ),
                      ),
                      SizedBox(width: 15),
                      Expanded(
                        child: CustomFullButton(
                          title: 'Save Changes',
                          isDialogue: true,
                          onTap: () async {
                            Navigator.pop(context);
                            onTap();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
  }

  Future<dynamic> showRemoveOfferDialogue(
    BuildContext context, {
    required VoidCallback onTap,
  }) async {
    if (Platform.isIOS) {
      return showCupertinoDialog(
        context: context,
        builder: (context) {
          return CupertinoAlertDialog(
            title: Column(
              children: [
                Image.asset(
                  AppIcons.updateChangeP,
                  fit: BoxFit.cover,
                  height: 80,
                  width: 80,
                ),
                const SizedBox(height: 10),
                HeaderTextBlack(
                  title: 'Remove Applied Offer?',
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ],
            ),
            content: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Center(
                child: BodyTextHint(
                  title:
                      'Are you sure you want to remove the applied offer before going back?',
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            actions: [
              CupertinoDialogAction(
                isDefaultAction: true,
                onPressed: () {
                  Navigator.pop(context);
                },
                child: BodyTextHint(
                  title: 'Cancel',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              CupertinoDialogAction(
                isDestructiveAction: true,
                onPressed: () async {
                  Navigator.pop(context);
                  onTap();
                },
                child: BodyTextColors(
                  title: 'Remove',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: GenericColors.darkRed,
                ),
              ),
            ],
          );
        },
      );
    } else {
      return showDialog(
        context: context,
        builder: (context) {
          return Dialog(
            insetPadding: const EdgeInsets.symmetric(horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Container(
              width: double.maxFinite,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.scaffoldBackground,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Center(
                    child: Image.asset(
                      AppIcons.updateChangeP,
                      height: 110,
                      width: 110,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 15),
                  HeaderTextBlack(
                    title: 'Remove Applied Offer?',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  BodyTextHint(
                    title:
                        'Are you sure you want to remove the applied offer and return to the previous page?',
                    fontSize: 13,
                    fontWeight: FontWeight.w300,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: CustomOutlineButton(
                          title: 'Cancel',
                          onTap: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CustomFullButton(
                          title: 'Remove',
                          color: GenericColors.darkRed,
                          isDialogue: true,
                          onTap: () async {
                            Navigator.pop(context);
                            onTap();
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );
    }
  }
}

class _RatingDialogContent extends StatefulWidget {
  const _RatingDialogContent();

  @override
  State<_RatingDialogContent> createState() => _RatingDialogContentState();
}

class _RatingDialogContentState extends State<_RatingDialogContent> {
  final ValueNotifier<int> rating = ValueNotifier(0);

  Future<void> addReview() async {
    final response = await context.read<AuthController>().addReview(
      review: rating.value,
    );
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      context.pop();
      Future.delayed(Duration(milliseconds: 300));
      SystemNavigator.pop();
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
    if (Platform.isIOS) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 200,
            width: double.maxFinite,
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Opacity(
                    opacity: .1,
                    child: Image.asset(
                      AppIcons.ratingStarP,
                      height: 180,
                      width: 180,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(top: 10, child: Image.asset(AppIcons.ratingHandP)),
                ],
              ),
            ),
          ),
          Column(
            children: [
              const SizedBox(height: 20),
              HeaderTextBlack(
                title: "Rate Our Application",
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              const SizedBox(height: 10),
              BodyTextHint(
                title:
                    'If you enjoy using this app, would you mind taking a moment to rate it? Thanks for the support',
                fontSize: 14,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ValueListenableBuilder(
                valueListenable: rating,
                builder: (context, value, _) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      5,
                      (index) => GestureDetector(
                        onTap: () => rating.value = index + 1,
                        child: Image.asset(
                          index < value
                              ? AppIcons.ratingStarP
                              : AppIcons.ratingStarOutlineP,
                          height: 30,
                          width: 30,
                          color: index < value ? null : AppColors.darkGrey,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 35),
              SizedBox(
                width: double.infinity,
                child: Builder(
                  builder: (context) {
                    if (context.watch<AuthController>().apiResponse.status ==
                        Status.LOADING) {
                      return ButtonProgressBar();
                    }
                    return CupertinoButton(
                      color: GenericColors.uploadPrimary,
                      borderRadius: BorderRadius.circular(30),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      onPressed: () async {
                        if (rating.value > 1) {
                          await addReview();
                        } else {
                          CustomToast.show(
                            context,
                            title: 'Please add rating',
                            isError: true,
                          );
                        }
                      },
                      child: BodyTextColors(
                        title: 'Rate Now',
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.whiteText,
                      ),
                    );
                  },
                ),
              ),
              TextButton(
                onPressed: () {
                  context.pop();
                  Future.delayed(Duration(milliseconds: 300));
                  SystemNavigator.pop();
                },
                child: BodyTextHint(
                  title: 'Skip',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),

              const SizedBox(height: 10),
            ],
          ),
        ],
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 200,
            width: double.maxFinite,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(30),
                topRight: Radius.circular(30),
              ),
              child: Stack(
                alignment: Alignment.topCenter,
                children: [
                  Opacity(
                    opacity: .1,
                    child: Image.asset(
                      AppIcons.ratingStarP,
                      height: 180,
                      width: 180,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 97,
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.whiteText,
                            GenericColors.homeTopPrimary,
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          height: 50,
                          width: 130,
                          decoration: const BoxDecoration(
                            color: AppColors.scaffoldBackground,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(200),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(top: 10, child: Image.asset(AppIcons.ratingHandP)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const SizedBox(height: 20),
                HeaderTextBlack(
                  title: "Rate Our Application",
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                const SizedBox(height: 10),
                BodyTextHint(
                  title:
                      'If you enjoy using this app, would you mind taking a moment to rate it? Thanks for the support',
                  fontSize: 14,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ValueListenableBuilder(
                  valueListenable: rating,
                  builder: (context, value, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        5,
                        (index) => GestureDetector(
                          onTap: () => rating.value = index + 1,
                          child: Image.asset(
                            index < value
                                ? AppIcons.ratingStarP
                                : AppIcons.ratingStarOutlineP,
                            height: 30,
                            width: 30,
                            color: index < value ? null : AppColors.darkGrey,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 35),
                SizedBox(
                  width: double.infinity,
                  child: Builder(
                    builder: (context) {
                      if (context.watch<AuthController>().apiResponse.status ==
                          Status.LOADING) {
                        return ButtonProgressBar();
                      }
                      return ElevatedButton(
                        onPressed: () async {
                          if (rating.value > 1) {
                            await addReview();
                          } else {
                            CustomToast.show(
                              context,
                              title: 'Please add rating',
                              isError: true,
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: GenericColors.uploadPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: BodyTextColors(
                          title: 'Rate Now',
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColors.whiteText,
                        ),
                      );
                    },
                  ),
                ),
                TextButton(
                  onPressed: () {
                    context.pop();
                    Future.delayed(Duration(milliseconds: 300));
                    SystemNavigator.pop();
                  },
                  child: BodyTextHint(
                    title: 'Skip',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CategoryDialogue {
  final GlobalKey<FormState> categoryFormKey = GlobalKey<FormState>();
  final TextEditingController addNewCategoryController =
      TextEditingController();

  Future<void> showAddCategoryDialogue(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 10),
          backgroundColor: AppColors.scaffoldBackground,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(10),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
            child: Form(
              key: categoryFormKey,
              child: Consumer<HomeController>(
                builder: (context, homeController, _) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            AppIcons.addCategoryP,
                            height: 24,
                            width: 24,
                          ),
                          const SizedBox(width: 10),
                          const HeaderTextBlack(
                            title: 'Add Category',
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          const Spacer(),
                          ClearCircleContainer(
                            onTap: () {
                              Navigator.pop(dialogContext);
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      CategoryTextField(
                        controller: addNewCategoryController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter category name';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          SizedBox(
                            width: 136,
                            child: CustomOutlineButton(
                              title: 'Cancel',
                              onTap:
                                  homeController.apiResponse.status ==
                                      Status.LOADING
                                  ? () {}
                                  : () {
                                      Navigator.pop(dialogContext);
                                    },
                            ),
                          ),
                          const SizedBox(width: 15),
                          SizedBox(
                            width: 136,
                            child:
                                homeController.newCategoryResponse.status ==
                                    Status.LOADING
                                ? const ButtonProgressBar()
                                : CustomFullButton(
                                    isDialogue: true,
                                    title: 'Apply',
                                    onTap: () async {
                                      if (!categoryFormKey.currentState!
                                          .validate()) {
                                        return;
                                      }
                                      final response = await homeController
                                          .addNewCategory(
                                            categoryName:
                                                addNewCategoryController.text
                                                    .trim(),
                                          );

                                      if (response.status == Status.COMPLETED) {
                                        final addedCategory =
                                            addNewCategoryController.text
                                                .trim();
                                        addNewCategoryController.clear();
                                        homeController.setSelectedCategory =
                                            addedCategory;
                                        if (!context.mounted) return;
                                        Navigator.pop(dialogContext);

                                        CustomToast.show(
                                          context,
                                          title:
                                              'Your category added successfully',
                                        );
                                      } else {
                                        if (!context.mounted) return;
                                        ExceptionHandler.handleUiException(
                                          context: context,
                                          status: response.status,
                                          message: response.message,
                                        );
                                      }
                                    },
                                  ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  static Future<void> showBannerTermsDialog(BuildContext context) {
    const List<String> terms = [
      '1. Once a banner is added, it can be edited if required.',
      '2. If a banner is added and deleted immediately, the paid amount will not be refunded.',
      '3. Please review all banner details carefully before confirming the booking.',
      '4. Once the banner booking is confirmed, the payment is non-refundable.',
      '5. Kindly add the banner only after understanding and accepting these conditions.',
    ];

    if (Platform.isIOS) {
      return showCupertinoDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) {
          return CupertinoAlertDialog(
            title: const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: HeaderTextBlack(
                title: 'Banner Booking Terms',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                textAlign: TextAlign.center,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: terms
                    .map(
                      (term) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: BodyTextColors(
                          title: term,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w400,
                          color: AppColors.darkText,
                          textAlign: TextAlign.start,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            actions: [
              CupertinoDialogAction(
                isDefaultAction: true,
                onPressed: () => Navigator.of(ctx).pop(),
                child: const BodyTextColors(
                  title: 'I Understand',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ],
          );
        },
      );
    }

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          backgroundColor: AppColors.scaffoldBackground,
          child: Container(
            width: double.maxFinite,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(15)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.info_outline_rounded,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: HeaderTextBlack(
                        title: 'Banner Booking Terms',
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                ...terms.map(
                  (term) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: BodyTextColors(
                      title: term,
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.darkText,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                CustomFullButton(
                  title: 'I Understand',
                  isDialogue: true,
                  onTap: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void dispose() {
    addNewCategoryController.dispose();
  }
}
