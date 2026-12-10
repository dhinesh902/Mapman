import 'package:flutter/material.dart';
import 'package:mapman/controller/profile_controller.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/utils/constants/enums.dart';
import 'package:mapman/utils/constants/text_styles.dart';
import 'package:mapman/utils/handlers/api_exception.dart';
import 'package:mapman/views/widgets/custom_buttons.dart';
import 'package:mapman/views/widgets/custom_snackbar.dart';
import 'package:mapman/views/widgets/custom_textfield.dart';
import 'package:provider/provider.dart';

class AddUpiBottomSheet {
  static Future<bool?> showAddUpiBottomSheet({
    required BuildContext context,
  }) async {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: const AddUpiBottomSheetContent(),
        );
      },
    );
  }
}

class AddUpiBottomSheetContent extends StatefulWidget {
  const AddUpiBottomSheetContent({super.key});

  @override
  State<AddUpiBottomSheetContent> createState() =>
      _AddUpiBottomSheetContentState();
}

class _AddUpiBottomSheetContentState extends State<AddUpiBottomSheetContent> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _upiController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  bool _isLoading = false;

  @override
  void initState() {
    // TODO: implement initState
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileController>().getMyUpi();
    });
    super.initState();
  }

  @override
  void dispose() {
    _upiController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _submitUpi() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isLoading = true;
    });

    final upi = _upiController.text.trim();
    final profileController = context.read<ProfileController>();

    final response = await profileController.addUpi(upi: upi);

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (response.status == Status.COMPLETED) {
      CustomToast.show(
        context,
        title: response.data?.toString() ?? 'UPI ID saved successfully',
      );
      Navigator.of(context).pop(true);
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
    _upiController.text =
        context.watch<ProfileController>().upiMyResponse.data ?? '';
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),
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
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          gradient: const LinearGradient(
                            colors: [
                              GenericColors.bannerBlue1,
                              GenericColors.bannerBlue2,
                              GenericColors.bannerBlue3,
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.account_balance_wallet_outlined,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            HeaderTextBlack(
                              title: 'Add UPI ID',
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                            SizedBox(height: 2),
                            BodyTextHint(
                              title: 'Required to receive payments & rewards',
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pop(false),
                        child: const Icon(
                          Icons.close,
                          size: 22,
                          color: AppColors.darkText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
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
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Icon(
                          Icons.info_outline,
                          color: AppColors.primary,
                          size: 18,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: BodyTextHint(
                            title:
                                'Please link your UPI ID before creating banners or offers so transactions can be processed seamlessly.',
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    controller: _upiController,
                    inputType: TextInputType.text,
                    textCapitalization: TextCapitalization.none,
                    title: 'UPI ID',
                    hintText: 'e.g. mobileNumber@upi or name@okaxis',
                    inputAction: TextInputAction.done,
                    focusNode: _focusNode,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter your UPI ID';
                      }
                      final text = value.trim();
                      if (!text.contains('@') || text.length < 3) {
                        return 'Please enter a valid UPI ID (e.g. name@upi)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: _isLoading
                        ? const ButtonProgressBar(isLogin: true)
                        : CustomFullButton(
                            title: 'Save & Continue',
                            isDialogue: true,
                            borderRadius: 6,
                            onTap: _submitUpi,
                          ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
