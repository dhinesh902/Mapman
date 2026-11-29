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
        appBar: const ActionBar(title: 'Transaction History'),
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
                      return _TransactionCard(
                        transaction: item,
                        color: colors[index % colors.length],
                        onTap: () => _showTransactionDetail(context, item),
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
                _DetailRow(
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
              _DetailRow(label: 'Shop Name', value: shopName),
              if (item.offerCouponCode != null &&
                  item.offerCouponCode!.trim().isNotEmpty)
                _DetailRow(
                  label: 'Coupon Applied',
                  value: item.offerCouponCode!.trim(),
                ),
              if (item.amount != null)
                _DetailRow(
                  label: 'Original Amount',
                  value: '₹${item.amount!.toStringAsFixed(0)}',
                ),
              if (discount > 0)
                _DetailRow(
                  label: 'Coupon Discount',
                  value: '- ₹${discount.toStringAsFixed(0)}',
                ),
              _DetailRow(
                label: 'Total Payable',
                value: '₹${totalPay.toStringAsFixed(0)}',
              ),
              _DetailRow(
                label: 'Payment Method',
                value: _formatPaymentMethod(item.paymentMethod),
              ),
              _DetailRow(
                label: 'Status',
                value: (item.status ?? 'Success').capitalize(),
              ),
              _DetailRow(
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
}

String _formatPaymentMethod(dynamic method) {
  if (method == null) return 'UPI';
  final str = method.toString().trim();
  if (str == '1') return 'UPI';
  if (str == '2') return 'Card';
  if (str == '3') return 'Net Banking';
  if (str.isEmpty) return 'UPI';
  return str.toUpperCase();
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({
    required this.transaction,
    required this.onTap,
    required this.color,
  });

  final OfferHistoryData transaction;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final String name = transaction.shopName ?? '';
    final String initial = name.isNotEmpty ? name[0].toUpperCase() : 'S';
    final num paidAmount = transaction.totalPay ?? transaction.amount ?? 0;
    final num discount = transaction.couponDiscount ?? 0;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.only(bottom: 5),
        padding: const EdgeInsets.all(16),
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
                  height: 42,
                  width: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        color.withValues(alpha: .12),
                        color.withValues(alpha: .04),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: color.withValues(alpha: .4)),
                  ),
                  child: BodyTextColors(
                    title: initial,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),

                const SizedBox(width: 14),

                // Name and Payment Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HeaderTextBlack(
                        title: name.capitalize(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Flexible(
                            child: BodyTextHint(
                              title: transaction.createdAt?.capitalize() ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: Container(
                              height: 3,
                              width: 3,
                              decoration: const BoxDecoration(
                                color: Color(0xFFCBD5E1),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          Flexible(
                            child: BodyTextHint(
                              title:
                                  (transaction.offerCouponCode != null &&
                                      transaction.offerCouponCode!
                                          .trim()
                                          .isNotEmpty)
                                  ? transaction.offerCouponCode!.trim()
                                  : _formatPaymentMethod(
                                      transaction.paymentMethod,
                                    ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              fontSize: 12,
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
                      title: '₹${paidAmount.toStringAsFixed(0)}',
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: GenericColors.darkGreen,
                    ),
                    const SizedBox(height: 6),
                    _StatusBadge(status: transaction.status),
                  ],
                ),
              ],
            ),

            // Additional Transaction / Offer Information
            if (transaction.id != null || discount > 0) ...[
              const SizedBox(height: 12),
              const Divider(height: 1, thickness: 1, color: Color(0xFFEDF0F5)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (transaction.id != null)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BodyTextHint(
                          title: 'Transaction Id : ',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                        HeaderTextPrimary(
                          title: '${transaction.id}',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ],
                    ),
                  if (discount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: BodyTextColors(
                        title: 'Saved ₹${discount.toStringAsFixed(0)}',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: GenericColors.darkGreen,
                      ),
                    )
                  else if (transaction.amount != null &&
                      transaction.totalPay != null &&
                      transaction.amount != transaction.totalPay)
                    BodyTextHint(
                      title: 'Bill: ₹${transaction.amount}',
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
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
    final normalized = status?.toLowerCase() ?? 'success';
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
        title: (status ?? 'Success').capitalize(),
        color: fg,
        fontSize: 11,
        fontWeight: FontWeight.w600,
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
            title: label.capitalize(),
            fontSize: 13,
            color: AppColors.darkGrey,
            fontWeight: FontWeight.w400,
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HeaderTextBlack(
                title: value.capitalize(),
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
