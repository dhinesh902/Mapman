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

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      if (data != null) 'data': data!.map((v) => v.toJson()).toList(),
    };
  }
}

class TransactionData {
  int? id;
  int? userId;
  int? shopId;
  int? couponId;
  num? amount;
  String? payoutId;
  String? mode;
  String? accountHolderName;
  String? accountNumber;
  String? ifscCode;
  String? upiId;
  String? status;
  num? previousWalletBalance;
  num? updatedWalletBalance;
  dynamic failureReason;
  String? createdAt;
  String? updatedAt;

  TransactionData({
    this.id,
    this.userId,
    this.shopId,
    this.couponId,
    this.amount,
    this.payoutId,
    this.mode,
    this.accountHolderName,
    this.accountNumber,
    this.ifscCode,
    this.upiId,
    this.status,
    this.previousWalletBalance,
    this.updatedWalletBalance,
    this.failureReason,
    this.createdAt,
    this.updatedAt,
  });

  TransactionData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userId = json['userId'];
    shopId = json['shopId'];
    couponId = json['couponId'];
    amount = json['amount'];
    payoutId = json['payoutId'];
    mode = json['mode'];
    accountHolderName = json['accountHolderName'];
    accountNumber = json['accountNumber'];
    ifscCode = json['ifscCode'];
    upiId = json['upiId'];
    status = json['status'];
    previousWalletBalance = json['previousWalletBalance'];
    updatedWalletBalance = json['updatedWalletBalance'];
    failureReason = json['failureReason'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'shopId': shopId,
      'couponId': couponId,
      'amount': amount,
      'payoutId': payoutId,
      'mode': mode,
      'accountHolderName': accountHolderName,
      'accountNumber': accountNumber,
      'ifscCode': ifscCode,
      'upiId': upiId,
      'status': status,
      'previousWalletBalance': previousWalletBalance,
      'updatedWalletBalance': updatedWalletBalance,
      'failureReason': failureReason,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}

class OfferTransactionHistory {
  int? status;
  List<OfferHistoryData>? data;

  OfferTransactionHistory({this.status, this.data});

  OfferTransactionHistory.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['data'] != null) {
      data = <OfferHistoryData>[];
      json['data'].forEach((v) {
        data!.add(OfferHistoryData.fromJson(v));
      });
    }
  }
}

class OfferHistoryData {
  int? id;
  int? profileId;
  int? shopId;
  String? shopName;
  String? offerCouponCode;
  dynamic amount;
  dynamic couponDiscount;
  dynamic totalPay;
  dynamic paymentMethod;
  String? paymentStatus;
  String? status;
  String? createdAt;
  String? updatedAt;

  OfferHistoryData({
    this.id,
    this.profileId,
    this.shopId,
    this.shopName,
    this.offerCouponCode,
    this.amount,
    this.couponDiscount,
    this.totalPay,
    this.paymentMethod,
    this.paymentStatus,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  OfferHistoryData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    profileId = json['profileId'];
    shopId = json['shopId'];
    shopName = json['shopName'];
    offerCouponCode = json['offerCouponCode'];
    amount = json['amount'];
    couponDiscount = json['couponDiscount'];
    totalPay = json['totalPay'];
    paymentMethod = json['paymentMethod'];
    paymentStatus = json['paymentStatus'];
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }
}
