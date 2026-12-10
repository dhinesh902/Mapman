import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mapman/controller/offer_controller.dart';
import 'package:mapman/model/payment_model.dart';
import 'package:mapman/routes/app_routes.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/utils/constants/enums.dart';
import 'package:mapman/utils/constants/images.dart';
import 'package:mapman/utils/constants/text_styles.dart';
import 'package:mapman/utils/handlers/api_exception.dart';
import 'package:mapman/views/widgets/action_bar.dart';
import 'package:mapman/views/widgets/custom_containers.dart';
import 'package:mapman/views/widgets/custom_dialogues.dart';
import 'package:mapman/views/widgets/custom_safearea.dart';
import 'package:mapman/views/widgets/custom_snackbar.dart';
import 'package:provider/provider.dart';

class BannerTransactionHistory extends StatefulWidget {
  const BannerTransactionHistory({super.key});

  @override
  State<BannerTransactionHistory> createState() =>
      _BannerTransactionHistoryState();
}

class _BannerTransactionHistoryState extends State<BannerTransactionHistory> {
  late OfferController offerController;

  @override
  void initState() {
    // TODO: implement initState
    offerController = context.read<OfferController>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      offerController.getBannerFeeTransactionHistory();
    });
    super.initState();
  }

  Future<void> _downloadInvoice(
    BannerTransactionHistoryData historyData,
  ) async {
    final int? logId = historyData.id;
    if (logId == null) return;

    CustomDialogues.showLoadingDialogue(context);
    try {
      final response = await offerController.generateBannerInvoice(
        bannerPaymentLog: logId,
      );
      if (!mounted) return;
      Navigator.pop(context);

      if (response.status == Status.COMPLETED) {
        final String invoiceUrl = response.data!;
        context.pushNamed(AppRoutes.invoicePdf, extra: invoiceUrl);
      } else if (response.status == Status.ERROR) {
        ExceptionHandler.handleUiException(
          context: context,
          status: response.status,
          message: response.message,
        );
      } else {
        CustomToast.show(
          context,
          title: 'Invoice URL not available',
          isError: true,
        );
      }
    } catch (e) {
      CustomToast.show(context, title: e.toString(), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    offerController = context.watch<OfferController>();
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackgroundDark,
        appBar: ActionBar(title: 'Transaction History'),
        body: Builder(
          builder: (context) {
            switch (offerController.bannerTransactionHistoryData.status) {
              case Status.INITIAL:
              case Status.LOADING:
                return CustomLoadingIndicator();
              case Status.COMPLETED:
                final histories =
                    offerController.bannerTransactionHistoryData.data ?? [];

                if (histories.isEmpty) {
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
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
                  itemCount: histories.length,
                  itemBuilder: (context, index) {
                    final item = histories[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ProfessionalPaymentCard(
                        historyData: item,
                        onDownloadInvoice: () => _downloadInvoice(item),
                      ),
                    );
                  },
                );
              case Status.ERROR:
                return CustomErrorTextWidget(
                  title:
                      offerController.bannerTransactionHistoryData.message ??
                      '',
                );
            }
          },
        ),
      ),
    );
  }
}

class ProfessionalPaymentCard extends StatefulWidget {
  final BannerTransactionHistoryData historyData;
  final VoidCallback? onDownloadInvoice;

  const ProfessionalPaymentCard({
    super.key,
    required this.historyData,
    this.onDownloadInvoice,
  });

  @override
  State<ProfessionalPaymentCard> createState() =>
      _ProfessionalPaymentCardState();
}

class _ProfessionalPaymentCardState extends State<ProfessionalPaymentCard> {
  bool _expanded = false;

  BannerTransactionHistoryData get d => widget.historyData;

  String _money(double v) {
    final symbol = d.currency == 'INR' ? '₹' : '${d.currency ?? ''} ';
    return '$symbol${v.toStringAsFixed(2)}';
  }

  String _formatDate(String date) {
    DateTime dateTime = DateTime.parse(date).toLocal();

    return DateFormat('d MMM yyyy hh:mm a').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    final isPaid = d.paymentStatus?.toLowerCase() == 'paid';
    final banner = double.tryParse(d.bannerCharge ?? '') ?? 0.0;
    final gst = double.tryParse(d.gst ?? '') ?? 0.0;
    final total = double.tryParse(d.total ?? '') ?? 0.0;
    final paidDate = d.paidAt ?? '';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteText,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.couponCardBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.couponTextDark.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            height: 38,
                            width: 38,
                            decoration: BoxDecoration(
                              color: AppColors.scaffoldBackgroundDark,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: EdgeInsets.all(7),
                            child: Image.network(
                              isPaid
                                  ? 'https://cdn-icons-png.flaticon.com/128/6953/6953015.png'
                                  : 'https://cdn-icons-png.flaticon.com/128/7646/7646714.png',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const HeaderTextBlack(
                                  title: 'Banner Promotion',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                                const SizedBox(height: 2),
                                BodyTextColors(
                                  title:
                                      '${d.days ?? 0} days'
                                      '${paidDate.isNotEmpty ? ' • ${_formatDate(paidDate)}' : ''}',
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.couponTextMuted,
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              HeaderTextBlack(
                                title: _money(total),
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                              const SizedBox(height: 4),
                              _StatusChip(isPaid: isPaid),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.lightWalletBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _MiniStat(
                                label: 'Banner charge',
                                value: _money(banner),
                              ),
                            ),
                            Container(
                              height: 28,
                              width: 1,
                              color: AppColors.primary.withValues(alpha: 0.15),
                            ),
                            Expanded(
                              child: _MiniStat(
                                label: 'GST (${d.gstPercent ?? '0'}%)',
                                value: _money(gst),
                                alignEnd: true,
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () => setState(() => _expanded = !_expanded),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              const Expanded(
                                child: BodyTextColors(
                                  title: 'Transaction details',
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.couponTextDark,
                                ),
                              ),
                              AnimatedRotation(
                                turns: _expanded ? 0.5 : 0,
                                duration: const Duration(milliseconds: 200),
                                child: const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 20,
                                  color: AppColors.couponTextMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      AnimatedCrossFade(
                        duration: const Duration(milliseconds: 220),
                        crossFadeState: _expanded
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        firstChild: const SizedBox(width: double.infinity),
                        secondChild: Column(
                          children: [
                            _DetailRow(
                              label: 'Order ID',
                              value: d.orderId ?? '—',
                            ),
                            _DetailRow(
                              label: 'Razorpay Order',
                              value: d.razorpayOrderId ?? '—',
                            ),
                            _DetailRow(
                              label: 'Payment ID',
                              value: d.razorpayPaymentId ?? '—',
                            ),
                            _DetailRow(
                              label: 'Method',
                              value: (d.paymentMethod ?? '—').toUpperCase(),
                              isLast: true,
                            ),
                          ],
                        ),
                      ),
                      if (isPaid && widget.onDownloadInvoice != null) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          height: 38,
                          child: OutlinedButton.icon(
                            onPressed: widget.onDownloadInvoice,
                            icon: const Icon(Icons.download_rounded, size: 17),
                            label: HeaderTextBlack(
                              title: 'Download Invoice',
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: BorderSide(color: AppColors.darkText),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final bool alignEnd;

  const _MiniStat({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: alignEnd ? 12 : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BodyTextColors(
            title: label,
            fontSize: 11,
            fontWeight: FontWeight.w400,
            color: AppColors.couponTextMuted,
          ),
          const SizedBox(height: 2),
          HeaderTextBlack(
            title: value,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final bool isPaid;

  const _StatusChip({required this.isPaid});

  @override
  Widget build(BuildContext context) {
    final Color color = isPaid
        ? GenericColors.darkGreen
        : GenericColors.darkRed;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPaid ? Icons.check_circle_rounded : Icons.error_rounded,
            size: 11,
            color: color,
          ),
          const SizedBox(width: 3),
          BodyTextColors(
            title: isPaid ? 'PAID' : 'FAILED',
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color: color,
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;

  const _DetailRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onLongPress: () {
        Clipboard.setData(ClipboardData(text: value));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$label copied'),
            duration: const Duration(seconds: 1),
          ),
        );
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 100,
              child: BodyTextColors(
                title: label,
                fontSize: 11.5,
                fontWeight: FontWeight.w400,
                color: AppColors.couponTextMuted,
              ),
            ),
            Expanded(
              child: BodyTextColors(
                title: value,
                textAlign: TextAlign.right,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.couponTextDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
