import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mapman/controller/offer_controller.dart';
import 'package:mapman/model/transaction_model.dart';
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
  int? _copiedCouponId;

  @override
  void initState() {
    super.initState();
    offerController = context.read<OfferController>();
    final copiedCode = offerController.copiedCouponCode;
    _copiedCouponId = offerController.copiedCouponId;
    if (copiedCode != null && copiedCode.isNotEmpty) {
      _couponController.text = copiedCode;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (offerController.couponsData.data == null ||
          offerController.couponsData.data!.isEmpty) {
        offerController.fetchAssignedCoupons();
      }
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
      int? couponId = _copiedCouponId ?? offerController.copiedCouponId;
      if (couponId == null) {
        final assigned = offerController.couponsData.data ?? [];
        for (final c in assigned) {
          if (c.couponCode?.trim().toUpperCase() == code.toUpperCase()) {
            couponId = c.couponId ?? c.id;
            break;
          }
        }
      }

      final response = await offerController.applyCoupons(
        couponCode: code,
        couponId: couponId,
      );

      if (!mounted) return;

      if (response.status == Status.COMPLETED) {
        _couponController.clear();
        _copiedCouponId = null;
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
              const SizedBox(height: 15),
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
                    onTap: () {
                      // context.pushNamed(AppRoutes.transactionHistory);
                    },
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
              const SizedBox(height: 10),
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
                        physics: NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: transactions.length,
                        separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final item = transactions[index];
                          List<Color> colors = Colors.primaries;
                          return _TransactionCard(
                            transaction: item,
                            color: colors[index],
                            onTap: () =>
                                _showTransactionDetail(context, item),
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
  void _showTransactionDetail(BuildContext context, TransactionData item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 4,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const HeaderTextBlack(
                    title: 'Transaction Details',
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                  _StatusBadge(status: item.status),
                ],
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.scaffoldBackgroundDark,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const BodyTextHint(
                      title: 'Amount',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    HeaderTextBlack(
                      title: '₹${item.amount?.toStringAsFixed(0) ?? '0'}',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              _DetailRow(
                label: 'Payout ID',
                value: item.payoutId ?? '-',
                trailing: item.payoutId != null
                    ? InkWell(
                  onTap: () {
                    Clipboard.setData(
                      ClipboardData(text: item.payoutId!),
                    );
                    CustomToast.show(
                      context,
                      title: 'Payout ID copied to clipboard',
                    );
                  },
                  child: const Icon(
                    Icons.copy_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                )
                    : null,
              ),
              _DetailRow(label: 'Payment Mode', value: item.mode ?? 'UPI'),
              if (item.accountHolderName != null &&
                  item.accountHolderName!.isNotEmpty)
                _DetailRow(
                  label: 'Account Holder',
                  value: item.accountHolderName!,
                ),
              if (item.upiId != null && item.upiId!.isNotEmpty)
                _DetailRow(label: 'UPI ID', value: item.upiId!),
              if (item.accountNumber != null && item.accountNumber!.isNotEmpty)
                _DetailRow(label: 'Account Number', value: item.accountNumber!),
              if (item.ifscCode != null && item.ifscCode!.isNotEmpty)
                _DetailRow(label: 'IFSC Code', value: item.ifscCode!),
              if (item.previousWalletBalance != null)
                _DetailRow(
                  label: 'Previous Balance',
                  value: '₹${item.previousWalletBalance}',
                ),
              if (item.updatedWalletBalance != null)
                _DetailRow(
                  label: 'Updated Balance',
                  value: '₹${item.updatedWalletBalance}',
                ),
              _DetailRow(
                label: 'Date & Time',
                value: item.createdAt?.capitalize() ?? '-',
              ),
              if (item.failureReason != null)
                Container(
                  margin: const EdgeInsets.only(top: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: Colors.red.shade700,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: BodyTextColors(
                          title: 'Failure: ${item.failureReason}',
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: GenericColors.darkRed,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: CustomFullButton(
                  title: 'Close',
                  isDialogue: true,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({
    required this.transaction,
    required this.onTap,
    required this.color,
  });

  final TransactionData transaction;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final name =
        transaction.accountHolderName ?? transaction.upiId ?? 'Shop Payout';
    final initial = name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'T';
    final amount = transaction.amount ?? 0;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.only(bottom: 5),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: AppColors.darkGrey.withValues(alpha: 0.045),
              blurRadius: 18,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  height: 40,
                  width: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        color.withValues(alpha: .1),
                        color.withValues(alpha: .05),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: color.withValues(alpha: .5)),
                  ),
                  child: BodyTextColors(
                    title: initial,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),

                const SizedBox(width: 16),

                // Name and Payment Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HeaderTextBlack(
                        title: name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          Flexible(
                            child: BodyTextHint(
                              title: transaction.createdAt?.capitalize() ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 7),
                            child: Container(
                              height: 4,
                              width: 4,
                              decoration: const BoxDecoration(
                                color: Color(0xFFCBD5E1),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),

                          Flexible(
                            child: BodyTextHint(
                              title: transaction.mode ?? 'UPI',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 10),

                // Amount and Status
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    BodyTextColors(
                      title: '+₹${amount.toStringAsFixed(0)}',
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: GenericColors.darkGreen,
                      letterSpacing: 1,
                    ),
                    const SizedBox(height: 9),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: BodyTextColors(
                        title: transaction.status ?? 'Success',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: GenericColors.darkGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // Additional Transaction Information
            if (transaction.payoutId != null &&
                transaction.payoutId.toString().isNotEmpty) ...[
              const SizedBox(height: 17),

              Divider(height: 1, thickness: 1, color: const Color(0xFFEDF0F5)),

              const SizedBox(height: 13),

              Row(
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.sell_outlined,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 7),
                      HeaderTextPrimary(
                        title: 'ID: ${transaction.payoutId}',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  if (transaction.previousWalletBalance != null &&
                      transaction.updatedWalletBalance != null)
                    Expanded(
                      child: BodyTextHint(
                        title:
                        '₹${transaction.previousWalletBalance} → ₹${transaction.updatedWalletBalance}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({this.status});

  final String? status;

  @override
  Widget build(BuildContext context) {
    final normalized = status?.toLowerCase() ?? 'processed';
    Color bg;
    Color fg;

    switch (normalized) {
      case 'processed':
      case 'success':
      case 'completed':
        bg = GenericColors.darkGreen.withValues(alpha: 0.12);
        fg = GenericColors.darkGreen;
        break;
      case 'failed':
      case 'rejected':
        bg = Colors.red.shade50;
        fg = Colors.red.shade700;
        break;
      case 'pending':
      case 'processing':
      default:
        bg = Colors.orange.shade50;
        fg = Colors.orange.shade800;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: BodyTextColors(
        title: (status ?? 'Processed').capitalize(),
        color: fg,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value, this.trailing});

  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          BodyTextColors(
            title: label,
            fontSize: 13,
            color: AppColors.darkGrey,
            fontWeight: FontWeight.w400,
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HeaderTextBlack(
                title: value,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              if (trailing != null) ...[const SizedBox(width: 6), trailing!],
            ],
          ),
        ],
      ),
    );
  }
}
