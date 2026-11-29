class BannerImagesModel {
  int? status;
  List<BannerData>? data;

  BannerImagesModel({this.status, this.data});

  BannerImagesModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['data'] != null) {
      data = <BannerData>[];
      json['data'].forEach((v) {
        data!.add(BannerData.fromJson(v));
      });
    }
  }
}

class BannerData {
  int? id;
  int? shopId;
  int? profileId;
  String? bannerType;
  String? type;
  dynamic image;
  String? headerText;
  String? fontColor;
  String? headerColor;
  String? backgroundColor;
  String? font;
  String? description;
  String? cta;
  String? backgroundImage;
  String? category;
  String? status;
  List<String>? bannerSchedule;

  BannerData({
    this.id,
    this.shopId,
    this.profileId,
    this.bannerType,
    this.type,
    this.image,
    this.headerText,
    this.fontColor,
    this.headerColor,
    this.backgroundColor,
    this.font,
    this.description,
    this.cta,
    this.backgroundImage,
    this.category,
    this.status,
    this.bannerSchedule,
  });

  BannerData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    shopId = json['shopId'];
    profileId = json['profileId'];
    bannerType = json['bannerType'];
    type = json['type'];
    image = json['image'];
    headerText = json['headerText'];
    fontColor = json['fontColor'];
    headerColor = json['headerColor'];
    backgroundColor = json['backgroundColor'];
    font = json['font'];
    description = json['description'];
    cta = json['cta'];
    backgroundImage = json['backgroundImage'];
    category = json['category'];
    status = json['status'];
    if (json['bannerSchedule'] != null) {
      bannerSchedule = json['bannerSchedule'].cast<String>();
    }
  }
}

class OfferModel {
  int? status;
  List<OfferData>? data;

  OfferModel({this.status, this.data});

  OfferModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['data'] != null) {
      data = <OfferData>[];
      json['data'].forEach((v) {
        data!.add(OfferData.fromJson(v));
      });
    }
  }
}

class OfferData {
  int? id;
  int? shopId;
  int? profileId;
  String? offerTitle;
  String? offerPercentage;
  String? offerExpiry;
  List<String>? offerDetails;
  List<String>? termsAndConditions;
  String? status;

  OfferData({
    this.id,
    this.shopId,
    this.profileId,
    this.offerTitle,
    this.offerPercentage,
    this.offerExpiry,
    this.offerDetails,
    this.termsAndConditions,
    this.status,
  });

  OfferData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    shopId = json['shopId'];
    profileId = json['profileId'];
    offerTitle = json['offerTitle'];
    offerPercentage = json['offerPercentage'];
    offerExpiry = json['offerExpiry'];
    if (json['offerDetails'] != null) {
      offerDetails = json['offerDetails'].cast<String>();
    }
    if (json['termsAndConditions'] != null) {
      termsAndConditions = json['termsAndConditions'].cast<String>();
    }
    status = json['status'];
  }
}

class BackgroundImageModel {
  int? status;
  List<BackgroundImageData>? data;

  BackgroundImageModel({this.status, this.data});

  BackgroundImageModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['data'] != null) {
      data = <BackgroundImageData>[];
      json['data'].forEach((v) {
        data!.add(BackgroundImageData.fromJson(v));
      });
    }
  }
}

class BackgroundImageData {
  int? id;
  String? backgroundImage;
  String? status;
  String? createdAt;
  String? updatedAt;

  BackgroundImageData({
    this.id,
    this.backgroundImage,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  BackgroundImageData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    backgroundImage = json['backgroundImage'];
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }
}

class OffersModel {
  int? status;
  List<OffersData>? data;

  OffersModel({this.status, this.data});

  OffersModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['data'] != null) {
      data = <OffersData>[];
      json['data'].forEach((v) {
        data!.add(OffersData.fromJson(v));
      });
    }
  }
}

class OffersData {
  int? id;
  int? shopId;
  int? profileId;
  String? offerTitle;
  String? offerPercentage;
  String? offerExpiry;
  List<String>? offerDetails;
  List<String>? termsAndConditions;
  String? openStatus;
  String? status;
  String? createdAt;
  String? updatedAt;
  bool? isOpened;
  String? offerCouponCode;
  bool? offerCouponApplied;

  OffersData({
    this.id,
    this.shopId,
    this.profileId,
    this.offerTitle,
    this.offerPercentage,
    this.offerExpiry,
    this.offerDetails,
    this.termsAndConditions,
    this.openStatus,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.isOpened,
    this.offerCouponCode,
    this.offerCouponApplied,
  });

  OffersData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    shopId = json['shopId'];
    profileId = json['profileId'];
    offerTitle = json['offerTitle'];
    offerPercentage = json['offerPercentage'];
    offerExpiry = json['offerExpiry'];
    if (json['offerDetails'] != null) {
      offerDetails = json['offerDetails'].cast<String>();
    }
    if (json['termsAndConditions'] != null) {
      termsAndConditions = json['termsAndConditions'].cast<String>();
    }
    openStatus = json['openStatus'];
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
    isOpened = json['isOpened'];
    offerCouponCode = json['offerCouponCode'] ?? json['couponCode'];
    offerCouponApplied = json['offerCouponApplied'] == true ||
        json['offerCouponApplied'] == 1 ||
        json['offerCouponApplied'] == 'true';
  }
}

class AvailableSlotModel {
  int? status;
  Data? data;

  AvailableSlotModel({this.status, this.data});

  AvailableSlotModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }
}

class Data {
  int? count;
  List<Banner>? banners;

  Data({this.count, this.banners});

  Data.fromJson(Map<String, dynamic> json) {
    count = json['count'];
    if (json['banners'] != null) {
      banners = <Banner>[];
      json['banners'].forEach((v) {
        banners!.add(Banner.fromJson(v));
      });
    }
  }
}

class Banner {
  int? id;
  int? shopId;
  int? profileId;
  String? bannerType;
  String? image;
  dynamic headerText;
  dynamic description;
  dynamic cta;
  dynamic illustration;
  dynamic color;
  List<String>? bannerSchedule;
  String? status;
  String? createdAt;
  String? updatedAt;

  Banner({
    this.id,
    this.shopId,
    this.profileId,
    this.bannerType,
    this.image,
    this.headerText,
    this.description,
    this.cta,
    this.illustration,
    this.color,
    this.bannerSchedule,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  Banner.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    shopId = json['shopId'];
    profileId = json['profileId'];
    bannerType = json['bannerType'];
    image = json['image'];
    headerText = json['headerText'];
    description = json['description'];
    cta = json['cta'];
    illustration = json['illustration'];
    color = json['color'];
    if (json['bannerSchedule'] != null) {
      bannerSchedule = json['bannerSchedule'].cast<String>();
    }
    status = json['status'];
    createdAt = json['createdAt'];
    updatedAt = json['updatedAt'];
  }
}

class ApplyOfferCouponModel {
  int? status;
  ApplyOfferCouponData? data;

  ApplyOfferCouponModel({this.status, this.data});

  ApplyOfferCouponModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    data = json['data'] != null
        ? ApplyOfferCouponData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'data': data?.toJson(),
    };
  }
}

class ApplyOfferCouponData {
  num? amount;
  num? couponDiscountPercentage;
  num? couponDiscountAmount;
  num? totalPay;
  num? cashbackEarn;
  String? applyType;
  int? couponId;

  ApplyOfferCouponData({
    this.amount,
    this.couponDiscountPercentage,
    this.couponDiscountAmount,
    this.totalPay,
    this.cashbackEarn,
    this.applyType,
    this.couponId,
  });

  ApplyOfferCouponData.fromJson(Map<String, dynamic> json) {
    amount = json['amount'];
    couponDiscountPercentage = json['couponDiscountPercentage'];
    couponDiscountAmount = json['couponDiscountAmount'];
    totalPay = json['totalPay'];
    cashbackEarn = json['cashbackEarn'];
    applyType = json['applyType'];
    couponId = json['couponId'] ?? json['id'];
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'couponDiscountPercentage': couponDiscountPercentage,
      'couponDiscountAmount': couponDiscountAmount,
      'totalPay': totalPay,
      'cashbackEarn': cashbackEarn,
      'applyType': applyType,
      if (couponId != null) 'couponId': couponId,
    };
  }
}

class PayNowModel {
  int? status;
  String? data;

  PayNowModel({this.status, this.data});

  PayNowModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    data = json['data']?.toString();
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'data': data,
    };
  }
}
