import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mapman/controller/offer_controller.dart';
import 'package:mapman/model/transaction_model.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/utils/constants/enums.dart';
import 'package:mapman/utils/constants/images.dart';
import 'package:mapman/utils/constants/text_styles.dart';
import 'package:mapman/utils/extensions/string_extensions.dart';
import 'package:mapman/utils/handlers/api_exception.dart';
import 'package:mapman/views/main_dashboard/profile/transaction_history.dart';
import 'package:mapman/views/widgets/action_bar.dart';
import 'package:mapman/views/widgets/custom_buttons.dart';
import 'package:mapman/views/widgets/custom_containers.dart';
import 'package:mapman/views/widgets/custom_dialogues.dart';
import 'package:mapman/views/widgets/custom_safearea.dart';
import 'package:mapman/views/widgets/custom_snackbar.dart';
import 'package:provider/provider.dart';

class ShopTransactionHistory extends StatefulWidget {
  const ShopTransactionHistory({super.key, required this.shopId});

  final int shopId;

  @override
  State<ShopTransactionHistory> createState() => _ShopTransactionHistoryState();
}

class _ShopTransactionHistoryState extends State<ShopTransactionHistory> {
  late OfferController offerController;

  @override
  void initState() {
    // TODO: implement initState
    offerController = context.read<OfferController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      offerController.getShopOfferCouponHistory(shopId: widget.shopId);
    });
    super.initState();
  }

  Future<void> updatePaymentStatus({
    required OfferHistoryData item,
    required String paymentStatus,
  }) async {
    final int historyId = item.id ?? 0;
    CustomDialogues.showLoadingDialogue(context);
    try {
      final response = await offerController.updateOfferCouponPaymentStatus(
        historyId: historyId,
        shopId: widget.shopId,
        paymentStatus: paymentStatus,
      );
      if (!mounted) return;
      if (response.status == Status.COMPLETED) {
        CustomToast.show(context, title: response.data);
        offerController.updateHistoryPaymentStatus(
          item: item,
          paymentStatus: paymentStatus,
        );
      } else if (response.status == Status.ERROR) {
        ExceptionHandler.handleUiException(
          context: context,
          status: response.status,
          message: response.message,
        );
      }
    } catch (e) {
      if (mounted) {
        CustomToast.show(context, title: e.toString());
      }
    } finally {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    offerController = context.watch<OfferController>();
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackgroundDark,
        appBar: ActionBar(title: "Shop Transaction History"),
        body: Builder(
          builder: (context) {
            switch (offerController.shopOfferHistoryData.status) {
              case Status.INITIAL:
              case Status.LOADING:
                return CustomLoadingIndicator();
              case Status.COMPLETED:
                final shopHistory =
                    offerController.shopOfferHistoryData.data ?? [];
                if (shopHistory.isEmpty) {
                  return EmptyDataContainer(
                    children: [
                      Image.asset(
                        AppIcons.transactionP,
                        height: 130,
                        width: 130,
                      ),
                      SizedBox(height: 20),
                      BodyTextColors(
                        title: 'No histories yet',
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.lightGreyHint,
                      ),
                    ],
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 20),
                  itemCount: shopHistory.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = shopHistory[index];
                    final List<Color> colors = Colors.primaries;
                    return TransactionCard(
                      transaction: item,
                      color: colors[index % colors.length],
                      onTap: () => _showTransactionDetail(context, item),
                      onNotPaidTap: () async {
                        await updatePaymentStatus(
                          item: item,
                          paymentStatus: 'unpaid',
                        );
                      },
                      onPaidTap: () async {
                        await updatePaymentStatus(
                          item: item,
                          paymentStatus: 'paid',
                        );
                      },
                    );
                  },
                );
              case Status.ERROR:
                return CustomErrorTextWidget(
                  title: offerController.shopOfferHistoryData.message ?? '',
                );
            }
          },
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
                label: 'Payment Status',
                value: (item.paymentStatus ?? '').capitalize(),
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
