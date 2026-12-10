import 'package:flutter/material.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/utils/constants/text_styles.dart';
import 'package:mapman/views/widgets/action_bar.dart';
import 'package:mapman/views/widgets/custom_buttons.dart';
import 'package:mapman/views/widgets/custom_drop_downs.dart';
import 'package:mapman/views/widgets/custom_safearea.dart';
import 'package:mapman/views/widgets/custom_textfield.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.amount});

  final String amount;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late TextEditingController amountController;
  late TextEditingController nameController;
  late TextEditingController accountNumberController;
  late TextEditingController ifscController;
  late TextEditingController upiController;

  final _formKey = GlobalKey<FormState>();

  String? payoutMode;

  late Razorpay _razorpay;
  final List<String> _logs = [];

  @override
  void initState() {
    // TODO: implement initState
    amountController = TextEditingController(text: widget.amount);
    nameController = TextEditingController();
    accountNumberController = TextEditingController();
    ifscController = TextEditingController();
    upiController = TextEditingController();

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    super.initState();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    amountController.dispose();
    _razorpay.clear();
    nameController.dispose();
    accountNumberController.dispose();
    ifscController.dispose();
    upiController.dispose();
    super.dispose();
  }

  void _log(String msg) {
    setState(
      () => _logs.insert(
        0,
        '[${DateTime.now().toIso8601String().substring(11, 19)}] $msg',
      ),
    );
  }

  void _handleSuccess(PaymentSuccessResponse response) {
    _log('SUCCESS — payment_id: ${response.paymentId}');
    _showDialog('Payment Success', 'Payment ID: ${response.paymentId}');
  }

  void _handleError(PaymentFailureResponse response) {
    _log(
      'ERROR — code: ${response.code}, msg: ${response.message}, error: ${response.error}',
    );
    _showDialog(
      'Payment Failed',
      'Code: ${response.code}\nMessage: ${response.message}\nError: ${response.error}',
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _log('EXTERNAL WALLET — ${response.walletName}');
    _showDialog('External Wallet', '${response.walletName}');
  }

  void _showDialog(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        contentPadding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),

        title: Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              color: AppColors.primary,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: HeaderTextBlack(
                title: title,
                fontSize: 19,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),

        content: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 300),
          child: SingleChildScrollView(
            child: HeaderTextBlack(title: message, fontSize: 15),
          ),
        ),

        actions: [
          CustomFullButton(
            isDialogue: true,
            title: 'Close',
            onTap: () {
              Navigator.pop(dialogContext);
            },
          ),
        ],
      ),
    );
  }

  void _openCheckout() {
    if (_formKey.currentState!.validate()) {
      var options = {
        'key': "rzp_test_U9mq9xq0KrgqmT",
        'amount': double.parse(amountController.text) * 100,
        'currency': 'INR',
        'name': 'MapMan',
        'prefill': {'contact': '7200176760', 'email': 'mapman7670@gmail.com'},
      };
      try {
        _razorpay.open(options);
      } catch (e) {
        _log('EXCEPTION: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomSafeArea(
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackgroundDark,
        appBar: ActionBar(title: "Payment"),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.all(10),
            children: [
              CustomTextField(
                title: "Amount",
                controller: amountController,
                hintText: "Enter amount",
                inputType: TextInputType.number,
                isReadOnly: true,
                inputAction: TextInputAction.done,
              ),
              SizedBox(height: 15),
              CustomTextField(
                title: "Account Holder Name",
                controller: nameController,
                hintText: "Enter name",
                inputType: TextInputType.text,
                inputAction: TextInputAction.next,
                validator: (value) {
                  if (value!.isEmpty) return "Please enter account holder name";
                  return null;
                },
              ),
              SizedBox(height: 15),
              CustomTextField(
                title: "Account Number",
                controller: accountNumberController,
                hintText: "Enter account number",
                inputType: TextInputType.text,
                inputAction: TextInputAction.next,
                validator: (value) {
                  if (value!.isEmpty) return "Please enter account number";
                  return null;
                },
              ),
              SizedBox(height: 15),
              CustomTextField(
                title: "UPI Id",
                controller: upiController,
                hintText: "Enter upi id",
                inputType: TextInputType.text,
                inputAction: TextInputAction.next,
                validator: (value) {
                  if (value!.isEmpty) return "Please enter upi id";
                  return null;
                },
              ),
              SizedBox(height: 15),
              CustomDropDownField(
                title: "Payout Mode",
                dropdownValue: payoutMode,
                items: ["UPI"],
                onChanged: (value) {},
                hintText: "Select payout mode",
                validator: (value) {
                  if (value == null) return "Please select payout mode";
                  return null;
                },
              ),
            ],
          ),
        ),
        bottomNavigationBar: CustomFullButton(
          title: "Pay  ₹${amountController.text}",
          onTap: _openCheckout,
        ),
      ),
    );
  }
}
