class CouponsModel {
  int? status;
  List<CouponData>? data;

  CouponsModel({this.status, this.data});

  CouponsModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['data'] != null) {
      data = <CouponData>[];
      json['data'].forEach((v) {
        data!.add(CouponData.fromJson(v));
      });
    }
  }
}

class CouponData {
  int? id;
  String? title;
  String? description;
  String? couponCode;
  int? couponId;
  dynamic couponAmount;
  String? scratchStatus;
  int? userId;
  String? status;
  String? createdAt;
  String? updatedAt;

  CouponData({
    this.id,
    this.title,
    this.description,
    this.couponCode,
    this.couponId,
    this.userId,
    this.couponAmount,
    this.scratchStatus,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  CouponData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    couponCode = json['couponCode'];
    couponId = json['couponId'];
    couponAmount = json['couponAmount'];
    scratchStatus = json['scratchStatus'];
    userId = json['userId'];
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }
}
