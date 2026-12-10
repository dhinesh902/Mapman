import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mapman/controller/offer_controller.dart';
import 'package:mapman/model/transaction_model.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/utils/constants/enums.dart';
import 'package:mapman/utils/constants/images.dart';
import 'package:mapman/utils/constants/text_styles.dart';
import 'package:mapman/utils/extensions/string_extensions.dart';
import 'package:mapman/views/widgets/action_bar.dart';
import 'package:mapman/views/widgets/add_upi_bottomsheet.dart';
import 'package:mapman/views/widgets/custom_buttons.dart';
import 'package:mapman/views/widgets/custom_containers.dart';
import 'package:mapman/views/widgets/custom_safearea.dart';
import 'package:mapman/views/widgets/custom_snackbar.dart';
import 'package:provider/provider.dart';

class TransactionHistoryPage extends StatefulWidget {
  const TransactionHistoryPage({super.key});

  @override
  State<TransactionHistoryPage> createState() => _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OfferController>().getOfferCouponHistory();
    });
  }

  Future<void> _refresh() async {
    await context.read<OfferController>().getOfferCouponHistory();
  }

  @override
  Widget build(BuildContext context) {
    final offerController = context.watch<OfferController>();
    final transactionState = offerController.offerHistoryData;
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackgroundDark,
        appBar: ActionBar(
          title: 'Transaction History',
          action: InkWell(
            onTap: () {
              AddUpiBottomSheet.showAddUpiBottomSheet(context: context);
            },
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: AppColors.primary,
              ),
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              margin: EdgeInsets.only(right: 10),
              child: BodyTextColors(
                title: 'Add UPI',
                fontSize: 14,
                color: AppColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        body: RefreshIndicator(
          onRefresh: _refresh,
          color: AppColors.primary,
          child: Builder(
            builder: (context) {
              switch (transactionState.status) {
                case Status.INITIAL:
                case Status.LOADING:
                  return const Center(child: CustomLoadingIndicator());
                case Status.ERROR:
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomErrorTextWidget(
                            title:
                                transactionState.message ??
                                'Failed to load transaction history',
                          ),
                          const SizedBox(height: 15),
                          SizedBox(
                            width: 120,
                            height: 40,
                            child: CustomFullButton(
                              title: 'Retry',
                              isDialogue: true,
                              onTap: _refresh,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                case Status.COMPLETED:
                  final allTransactions = transactionState.data ?? [];
                  if (allTransactions.isEmpty) {
                    return EmptyDataContainer(
                      children: [
                        Image.asset(AppIcons.walletP, height: 90, width: 90),
                        const SizedBox(height: 20),
                        const BodyTextHint(
                          title: 'No Data Found here',
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 20),
                    itemCount: allTransactions.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = allTransactions[index];
                      final List<Color> colors = Colors.primaries;
                      return TransactionCard(
                        transaction: item,
                        color: colors[index % colors.length],
                        onTap: () => _showTransactionDetail(context, item),
                        onNotPaidTap: null,
                        onPaidTap: null,
                      );
                    },
                  );
              }
            },
          ),
        ),
      ),
    );
  }

  void _showTransactionDetail(BuildContext context, OfferHistoryData item) {
    final num totalPay = item.totalPay ?? item.amount ?? 0;
    final num discount = item.couponDiscount ?? 0;
    final String shopName =
        (item.shopName != null && item.shopName!.trim().isNotEmpty)
        ? item.shopName!.trim()
        : 'Shop Transaction';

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
                      title: 'Total Paid',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    HeaderTextBlack(
                      title: '₹${totalPay.toStringAsFixed(0)}',
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              if (item.id != null)
                DetailRow(
                  label: 'Order ID',
                  value: '${item.id}',
                  trailing: InkWell(
                    onTap: () {
                      Clipboard.setData(
                        ClipboardData(text: item.id.toString()),
                      );
                      CustomToast.show(
                        context,
                        title: 'Order ID copied to clipboard',
                      );
                    },
                    child: const Icon(
                      Icons.copy_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              DetailRow(label: 'Shop Name', value: shopName),
              if (item.offerCouponCode != null &&
                  item.offerCouponCode!.trim().isNotEmpty)
                DetailRow(
                  label: 'Coupon Applied',
                  value: item.offerCouponCode!.trim(),
                ),
              if (item.amount != null)
                DetailRow(
                  label: 'Original Amount',
                  value: '₹${item.amount!.toStringAsFixed(0)}',
                ),
              if (discount > 0)
                DetailRow(
                  label: 'Coupon Discount',
                  value: '- ₹${discount.toStringAsFixed(0)}',
                ),
              DetailRow(
                label: 'Total Payable',
                value: '₹${totalPay.toStringAsFixed(0)}',
              ),
              DetailRow(label: 'Payment Method', value: item.paymentMethod),
              DetailRow(
                label: 'Status',
                value: (item.paymentStatus ?? 'Success').capitalize(),
                valueColor: paymentStatusColor(
                  item.paymentStatus?.capitalize() ?? '',
                ),
              ),
              DetailRow(
                label: 'Date & Time',
                value: item.createdAt?.capitalize() ?? '-',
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

  Color paymentStatusColor(String status) {
    switch (status) {
      case "Pending":
        return Colors.orange;
      case "Paid":
        return GenericColors.darkGreen;
      default:
        return GenericColors.darkRed;
    }
  }
}

class TransactionCard extends StatelessWidget {
  const TransactionCard({
    super.key,
    required this.transaction,
    required this.onTap,
    required this.color,
    this.onNotPaidTap,
    this.onPaidTap,
  });

  final OfferHistoryData transaction;
  final VoidCallback onTap;
  final Color color;
  final VoidCallback? onNotPaidTap;
  final VoidCallback? onPaidTap;

  Color _statusColor(String s) {
    switch (s) {
      case 'paid':
      case 'success':
      case 'completed':
        return GenericColors.darkGreen;
      case 'pending':
        return Colors.orange.shade700;
      default:
        return GenericColors.darkRed;
    }
  }

  IconData _statusIcon(String s) {
    switch (s) {
      case 'paid':
      case 'success':
      case 'completed':
        return Icons.check_circle_rounded;
      case 'pending':
        return Icons.schedule_rounded;
      default:
        return Icons.cancel_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final String name = transaction.shopName ?? '';
    final String initial = name.isNotEmpty ? name[0].toUpperCase() : 'S';
    final num paidAmount = transaction.totalPay ?? transaction.amount ?? 0;
    final num discount = transaction.couponDiscount ?? 0;

    final bool hasCoupon =
        transaction.offerCouponCode?.trim().isNotEmpty ?? false;
    final String paymentInfo = hasCoupon
        ? transaction.offerCouponCode!.trim()
        : (transaction.paymentMethod ?? '').trim();

    final String rawStatus = (transaction.paymentStatus ?? '').trim();
    final String statusKey = rawStatus.toLowerCase();
    final Color statusColor = _statusColor(statusKey);
    final bool hasActions = onNotPaidTap != null || onPaidTap != null;

    // Footer info tiles (only the ones that have data).
    final List<Widget> infoTiles = [
      if (paymentInfo.isNotEmpty)
        _InfoTile(
          icon: hasCoupon
              ? Icons.local_offer_outlined
              : Icons.account_balance_wallet_outlined,
          label: hasCoupon ? 'COUPON' : 'PAID VIA',
          value: paymentInfo,
        ),
      if (transaction.id != null)
        _InfoTile(
          icon: Icons.info,
          label: 'TXN ID',
          value: '${transaction.id}',
        ),
      if (discount > 0)
        _InfoTile(
          icon: Icons.savings_outlined,
          label: 'YOU SAVED',
          value: '₹${discount.toStringAsFixed(0)}',
          valueColor: GenericColors.darkGreen,
        ),
    ];

    return Container(
      height: hasActions ? 220 : 170,
      decoration: BoxDecoration(
        color: AppColors.whiteText,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.couponTextDark.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 40,
                            width: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: AppColors.scaffoldBackgroundDark,
                            ),
                            child: HeaderTextBlack(
                              title: initial,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                HeaderTextBlack(
                                  title: name.isNotEmpty
                                      ? name.capitalize()
                                      : 'Transaction',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      size: 11,
                                      color: AppColors.couponTextMuted,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: BodyTextColors(
                                        title: transaction.createdAt ?? '',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w400,
                                        color: AppColors.couponTextMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              BodyTextColors(
                                title: '₹${paidAmount.toStringAsFixed(0)}',
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.couponTextDark,
                              ),
                              if (rawStatus.isNotEmpty) ...[
                                const SizedBox(height: 5),
                                Container(
                                  padding: const EdgeInsets.fromLTRB(
                                    6,
                                    3,
                                    9,
                                    3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        _statusIcon(statusKey),
                                        size: 12,
                                        color: statusColor,
                                      ),
                                      const SizedBox(width: 4),
                                      BodyTextColors(
                                        title: rawStatus.capitalize(),
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: statusColor,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),

                      // ── Receipt-style details strip ──
                      if (infoTiles.isNotEmpty) ...[
                        const SizedBox(height: 14),
                        const _DashedDivider(),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF7F9FC),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (int i = 0; i < infoTiles.length; i++) ...[
                                if (i > 0)
                                  Container(
                                    width: 1,
                                    height: 28,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    color: const Color(0xFFE3E8EF),
                                  ),
                                Expanded(child: infoTiles[i]),
                              ],
                            ],
                          ),
                        ),
                      ],

                      // ── Actions ──
                      if (hasActions) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            if (onNotPaidTap != null)
                              Expanded(
                                child: _ActionButton(
                                  label: 'Not Paid',
                                  icon: Icons.close_rounded,
                                  onTap: onNotPaidTap!,
                                  filled: false,
                                ),
                              ),
                            if (onNotPaidTap != null && onPaidTap != null)
                              const SizedBox(width: 10),
                            if (onPaidTap != null)
                              Expanded(
                                child: _ActionButton(
                                  label: 'Paid',
                                  icon: Icons.check_rounded,
                                  onTap: onPaidTap!,
                                  filled: true,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small label + value block used in the receipt strip.
class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(icon, size: 11, color: AppColors.couponTextSubtle),
            const SizedBox(width: 4),
            Flexible(
              child: BodyTextColors(
                title: label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                color: AppColors.couponTextSubtle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        BodyTextColors(
          title: value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: valueColor ?? AppColors.couponTextSlate,
        ),
      ],
    );
  }
}

/// Dashed separator for the "receipt" feel.
class _DashedDivider extends StatelessWidget {
  const _DashedDivider();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const double dashWidth = 5;
        const double dashGap = 4;
        final int count = (constraints.maxWidth / (dashWidth + dashGap))
            .floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(
            count,
            (_) => Container(
              width: dashWidth,
              height: 1,
              color: const Color(0xFFDDE3EA),
            ),
          ),
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
    required this.filled,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final Color base = filled ? GenericColors.darkGreen : GenericColors.darkRed;
    final Color fg = filled ? AppColors.whiteText : base;

    return Material(
      color: filled ? base : base.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: filled
                ? null
                : Border.all(color: base.withValues(alpha: 0.35)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
              BodyTextColors(
                title: label,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DetailRow extends StatelessWidget {
  const DetailRow({
    super.key,
    required this.label,
    required this.value,
    this.trailing,
    this.valueColor = AppColors.darkText,
  });

  final String label;
  final String value;
  final Widget? trailing;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BodyTextColors(
            title: label.capitalize(),
            fontSize: 13,
            color: AppColors.darkGrey,
            fontWeight: FontWeight.w400,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Flexible(
                  child: BodyTextColors(
                    title: value.capitalize(),
                    textAlign: TextAlign.right,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: valueColor,
                  ),
                ),
                if (trailing != null) ...[const SizedBox(width: 6), trailing!],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
