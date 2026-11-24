class TransactionHistoryModel {
  int? status;
  List<TransactionData>? data;

  TransactionHistoryModel({this.status, this.data});

  TransactionHistoryModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['data'] != null) {
      data = <TransactionData>[];
      json['data'].forEach((v) {
        data!.add(TransactionData.fromJson(v));
      });
    }
  }
}

class TransactionData {
  int? id;
  int? userId;
  int? couponId;
  int? amount;
  String? payoutId;
  String? mode;
  String? status;
  int? previousWalletBalance;
  int? updatedWalletBalance;
  dynamic failureReason;
  String? createdAt;
  String? updatedAt;

  TransactionData(
      {this.id,
        this.userId,
        this.couponId,
        this.amount,
        this.payoutId,
        this.mode,
        this.status,
        this.previousWalletBalance,
        this.updatedWalletBalance,
        this.failureReason,
        this.createdAt,
        this.updatedAt});

  TransactionData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['userId'];
    couponId = json['couponId'];
    amount = json['amount'];
    payoutId = json['payoutId'];
    mode = json['mode'];
    status = json['status'];
    previousWalletBalance = json['previousWalletBalance'];
    updatedWalletBalance = json['updatedWalletBalance'];
    failureReason = json['failureReason'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }
}
