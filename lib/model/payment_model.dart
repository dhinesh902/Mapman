class PaymentStatusModel {
  int? status;
  PaymentResponseData? data;

  PaymentStatusModel({this.status, this.data});

  PaymentStatusModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    data = json['data'] != null
        ? PaymentResponseData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class PaymentResponseData {
  String? orderId;
  int? price;
  String? razorpayId;

  PaymentResponseData({this.orderId, this.price, this.razorpayId});

  PaymentResponseData.fromJson(Map<String, dynamic> json) {
    orderId = json['orderId'];
    price = json['price'];
    razorpayId = json['razorpayId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['orderId'] = orderId;
    data['price'] = price;
    data['razorpayId'] = razorpayId;
    return data;
  }
}

class VerifyPaymentStatusModel {
  int? status;
  VerifyPaymentResponseData? data;

  VerifyPaymentStatusModel({this.status, this.data});

  VerifyPaymentStatusModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    data = json['data'] != null
        ? VerifyPaymentResponseData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class VerifyPaymentResponseData {
  String? message;
  String? orderId;
  String? razorpayOrderId;
  String? razorpayPaymentId;
  String? paymentStatus;

  VerifyPaymentResponseData({
    this.message,
    this.orderId,
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.paymentStatus,
  });

  VerifyPaymentResponseData.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    orderId = json['orderId'];
    razorpayOrderId = json['razorpayOrderId'];
    razorpayPaymentId = json['razorpayPaymentId'];
    paymentStatus = json['paymentStatus'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    data['orderId'] = orderId;
    data['razorpayOrderId'] = razorpayOrderId;
    data['razorpayPaymentId'] = razorpayPaymentId;
    data['paymentStatus'] = paymentStatus;
    return data;
  }
}

class BannerTransactionHistoryModel {
  int? status;
  List<BannerTransactionHistoryData>? data;

  BannerTransactionHistoryModel({this.status, this.data});

  BannerTransactionHistoryModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['data'] != null) {
      data = <BannerTransactionHistoryData>[];
      json['data'].forEach((v) {
        data!.add(BannerTransactionHistoryData.fromJson(v));
      });
    }
  }
}

class BannerTransactionHistoryData {
  int? id;
  int? profileId;
  int? shopId;
  int? chargeId;
  int? days;
  String? bannerCharge;
  String? gstPercent;
  String? gst;
  String? total;
  String? currency;
  String? paymentMethod;
  String? orderId;
  String? razorpayOrderId;
  String? razorpayPaymentId;
  String? razorpaySignature;
  String? paymentStatus;
  Null? failureReason;
  String? paidAt;
  String? createdAt;
  String? updatedAt;

  BannerTransactionHistoryData({
    this.id,
    this.profileId,
    this.shopId,
    this.chargeId,
    this.days,
    this.bannerCharge,
    this.gstPercent,
    this.gst,
    this.total,
    this.currency,
    this.paymentMethod,
    this.orderId,
    this.razorpayOrderId,
    this.razorpayPaymentId,
    this.razorpaySignature,
    this.paymentStatus,
    this.failureReason,
    this.paidAt,
    this.createdAt,
    this.updatedAt,
  });

  BannerTransactionHistoryData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    profileId = json['profileId'];
    shopId = json['shopId'];
    chargeId = json['chargeId'];
    days = json['days'];
    bannerCharge = json['bannerCharge'];
    gstPercent = json['gstPercent'];
    gst = json['gst'];
    total = json['total'];
    currency = json['currency'];
    paymentMethod = json['paymentMethod'];
    orderId = json['orderId'];
    razorpayOrderId = json['razorpayOrderId'];
    razorpayPaymentId = json['razorpayPaymentId'];
    razorpaySignature = json['razorpaySignature'];
    paymentStatus = json['paymentStatus'];
    failureReason = json['failureReason'];
    paidAt = json['paidAt'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }
}


class BannerChargeModel {
  int? status;
  BannerChargeData? data;

  BannerChargeModel({this.status, this.data});

  BannerChargeModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    data = json['data'] != null ? BannerChargeData.fromJson(json['data']) : null;
  }

}

class BannerChargeData {
  int? id;
  String? bannerCharge;
  String? gst;
  String? total;
  String? status;
  String? createdAt;
  String? updatedAt;

  BannerChargeData(
      {this.id,
      this.bannerCharge,
      this.gst,
      this.total,
      this.status,
      this.createdAt,
      this.updatedAt});

  BannerChargeData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    bannerCharge = json['bannerCharge'];
    gst = json['gst'];
    total = json['total'];
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }
}
