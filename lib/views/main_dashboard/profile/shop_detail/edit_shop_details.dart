import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mapman/controller/home_controller.dart';
import 'package:mapman/controller/place_controller.dart';
import 'package:mapman/controller/profile_controller.dart';
import 'package:mapman/model/shop_detail_model.dart';
import 'package:mapman/routes/app_routes.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/utils/constants/enums.dart';
import 'package:mapman/utils/constants/images.dart';
import 'package:mapman/utils/constants/text_styles.dart';
import 'package:mapman/utils/handlers/api_exception.dart';
import 'package:mapman/utils/storage/session_manager.dart';
import 'package:mapman/views/main_dashboard/profile/shop_detail/register_shop_detail.dart';
import 'package:mapman/views/widgets/action_bar.dart';
import 'package:mapman/views/widgets/custom_buttons.dart';
import 'package:mapman/views/widgets/custom_containers.dart';
import 'package:mapman/views/widgets/custom_dialogues.dart';
import 'package:mapman/views/widgets/custom_image.dart';
import 'package:mapman/views/widgets/custom_safearea.dart';
import 'package:mapman/views/widgets/custom_snackbar.dart';
import 'package:mapman/views/widgets/custom_textfield.dart';
import 'package:mapman/views/widgets/custom_time_picker.dart';
import 'package:mapman/views/widgets/category_chip_selection.dart';
import 'package:provider/provider.dart';

class EditShopDetail extends StatefulWidget {
  const EditShopDetail({super.key, required this.shopDetailData});

  final ShopDetailData shopDetailData;

  @override
  State<EditShopDetail> createState() => _EditShopDetailState();
}

class _EditShopDetailState extends State<EditShopDetail> {
  late ProfileController profileController;
  late HomeController homeController;
  late PlaceController placeController;

  late ShopDetailData shopDetailData;

  final formKey = GlobalKey<FormState>();
  final categoryFormKey = GlobalKey<FormState>();

  late TextEditingController shopNameController,
      descriptionController,
      locationController,
      openTimeController,
      websiteLinkController,
      phoneNumberController,
      shopNumberController,
      whatsAppNumberController,
      addNewCategoryController,
      closeTimeController;

  late String _initialWebsiteLink;
  late String _initialShopName;
  late String _initialDescription;
  late String _initialShopNumber;
  late String _initialLocation;
  late String _initialOpenTime;
  late String _initialCloseTime;
  late String _initialWhatsapp;
  late String _initialCategory;

  final ValueNotifier<File?> shopImageNotifier = ValueNotifier(null);

  final ValueNotifier<Map<String, File?>> shopImagesNotifier = ValueNotifier({
    "photo1": null,
    "photo2": null,
    "photo3": null,
    "photo4": null,
  });

  @override
  void initState() {
    // TODO: implement initState
    shopDetailData = widget.shopDetailData;
    homeController = context.read<HomeController>();
    profileController = context.read<ProfileController>();
    placeController = context.read<PlaceController>();

    shopNameController = TextEditingController();
    descriptionController = TextEditingController();
    phoneNumberController = TextEditingController();
    websiteLinkController = TextEditingController();
    addNewCategoryController = TextEditingController();
    shopNumberController = TextEditingController();
    locationController = TextEditingController();
    whatsAppNumberController = TextEditingController();
    openTimeController = TextEditingController();
    closeTimeController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      placeController.setSelectedShopLatLong = null;
      getShopDetails();
    });
    super.initState();
  }

  @override
  void dispose() {
    shopNameController.dispose();
    descriptionController.dispose();
    phoneNumberController.dispose();
    whatsAppNumberController.dispose();
    locationController.dispose();
    websiteLinkController.dispose();
    addNewCategoryController.dispose();
    openTimeController.dispose();
    closeTimeController.dispose();
    shopNumberController.dispose();
    shopImageNotifier.dispose();
    shopImagesNotifier.dispose();
    super.dispose();
  }

  void getShopDetails() {
    shopNameController.text = shopDetailData.shopName ?? '';
    descriptionController.text = shopDetailData.description ?? '';
    phoneNumberController.text = getLast10Digits(
      shopDetailData.registerNumber ?? '',
    );
    shopNumberController.text = getLast10Digits(
      shopDetailData.shopNumber ?? '',
    );
    locationController.text = shopDetailData.address ?? '';
    websiteLinkController.text = shopDetailData.websiteLink ?? '';
    openTimeController.text = shopDetailData.openTime ?? '';
    closeTimeController.text = shopDetailData.closeTime ?? '';
    whatsAppNumberController.text = getLast10Digits(
      shopDetailData.whatsappNumber ?? '',
    );
    homeController.setSelectedCategory = shopDetailData.category ?? '';
    profileController.setShopImages = [
      shopDetailData.image1,
      shopDetailData.image2,
      shopDetailData.image3,
      shopDetailData.image4,
    ];
    if (whatsAppNumberController.text == phoneNumberController.text) {
      profileController.setIsActiveWhatsappNumber = true;
    } else {
      profileController.setIsActiveWhatsappNumber = false;
    }
    if (shopNumberController.text == phoneNumberController.text) {
      profileController.setIsActive = true;
    } else {
      profileController.setIsActive = false;
    }

    /// initial data
    _initialShopName = shopNameController.text;
    _initialDescription = descriptionController.text;
    _initialShopNumber = shopNumberController.text;
    _initialWebsiteLink = websiteLinkController.text;
    _initialLocation = locationController.text;
    _initialOpenTime = openTimeController.text;
    _initialCloseTime = closeTimeController.text;
    _initialWhatsapp = whatsAppNumberController.text;
    _initialCategory = shopDetailData.category ?? '';
  }

  String getLast10Digits(String phone) {
    String digitsOnly = phone.replaceAll(RegExp(r'\D'), '');

    if (digitsOnly.length > 10) {
      return digitsOnly.substring(digitsOnly.length - 10);
    }

    return digitsOnly;
  }

  Future<void> updateShopDetail() async {
    final shopImages = ShopDetailImages(
      shopImage: shopImageNotifier.value,
      image1: profileController.shopImages[0] == null
          ? shopImagesNotifier.value['photo1']
          : null,
      image2: profileController.shopImages[1] == null
          ? shopImagesNotifier.value['photo2']
          : null,
      image3: profileController.shopImages[2] == null
          ? shopImagesNotifier.value['photo3']
          : null,
      image4: profileController.shopImages[3] == null
          ? shopImagesNotifier.value['photo4']
          : null,
    );

    final lat =
        placeController.selectedShopLatLong?.latitude.toString() ??
        shopDetailData.lat;

    final lng =
        placeController.selectedShopLatLong?.longitude.toString() ??
        shopDetailData.long;

    final shopDetail = ShopDetailData(
      shopName: shopNameController.text.trim(),
      category: homeController.category,
      description: descriptionController.text.trim(),
      address: locationController.text.trim(),
      registerNumber: phoneNumberController.text.trim(),
      whatsappNumber: whatsAppNumberController.text.trim(),
      shopNumber: shopNumberController.text.trim(),
      openTime: openTimeController.text.trim(),
      closeTime: closeTimeController.text.trim(),
      lat: lat ?? '',
      long: lng ?? '',
      type: 'update',
      websiteLink: websiteLinkController.text.trim(),
      id: shopDetailData.id,
    );

    final response = await profileController.registerShop(
      shopImages: shopImages,
      shopDetail: shopDetail,
    );
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      await CustomDialogues.showSuccessDialog(
        context,
        title: 'Successfully Updated!',
        body: 'Your shop details have been updated successfully.',
      );
      if (!mounted) return;
      context.pop();
      await profileController.getShopList();
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  Future<void> deleteShopImage({
    required int shopId,
    required String input,
  }) async {
    final response = await profileController.deleteShopImage(
      shopId: shopId,
      input: input,
    );
    if (!mounted) return;
    if (response.status == Status.ERROR) {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  Future<void> deleteShop({required int shopId}) async {
    CustomDialogues.showLoadingDialogue(context);
    final response = await profileController.deleteShop(shopId: shopId);
    if (!mounted) return;

    // Pop the loading dialog
    Navigator.of(context, rootNavigator: true).pop();

    if (response.status == Status.COMPLETED) {
      await CustomDialogues().showDeleteDialog(
        context,
        body: 'Shop details deleted successfully',
      );
      if (!mounted) return;
      // Pop the EditShopDetail page itself
      context.pop();
      await profileController.getShopList();
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  Future<void> addShopCategory() async {
    final response = await homeController.addNewCategory(
      categoryName: addNewCategoryController.text.trim(),
    );
    if (!mounted) return;
    if (response.status == Status.COMPLETED) {
      CustomToast.show(context, title: 'Your category added successfully');
    } else {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  String formatTimeOfDay(TimeOfDay tod) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, tod.hour, tod.minute);
    return DateFormat.jm().format(dt);
  }

  bool hasChanges() {
    if (shopNameController.text != _initialShopName) return true;
    if (descriptionController.text != _initialDescription) return true;
    if (websiteLinkController.text != _initialWebsiteLink) return true;
    // if (phoneNumberController.text != _initialPhoneNumber) return true;
    if (shopNumberController.text != _initialShopNumber) return true;
    if (locationController.text != _initialLocation) return true;
    if (openTimeController.text != _initialOpenTime) return true;
    if (closeTimeController.text != _initialCloseTime) return true;
    if (whatsAppNumberController.text != _initialWhatsapp) return true;
    if (homeController.category != _initialCategory) return true;

    if (shopImageNotifier.value != null) return true;
    if (shopImagesNotifier.value.values.any((e) => e != null)) return true;

    return false;
  }

  @override
  Widget build(BuildContext context) {
    homeController = context.watch<HomeController>();
    profileController = context.watch<ProfileController>();
    placeController = context.watch<PlaceController>();
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;

        if (!hasChanges()) {
          Navigator.pop(context);
          return;
        }

        await CustomDialogues().showUpdateReviewDialogue(
          context,
          onTap: () async {
            if (formKey.currentState!.validate()) {
              if (homeController.category == null ||
                  homeController.category!.trim().isEmpty) {
                CustomToast.show(
                  context,
                  title: 'Please select category',
                  isError: true,
                );
                return;
              }
              Navigator.pop(context); // Pop the confirmation dialog
              await updateShopDetail();
            } else {
              Navigator.pop(context); // Pop the confirmation dialog
              CustomToast.show(
                context,
                title: 'Please fill all required fields correctly',
                isError: true,
              );
            }
          },
        );
      },
      child: CustomSafeArea(
        child: Scaffold(
          backgroundColor: AppColors.scaffoldBackgroundDark,
          appBar: ActionBar(
            title: 'Edit Shop Details',
            onTap: () async {
              if (!hasChanges()) {
                Navigator.pop(context);
                return;
              }

              await CustomDialogues().showUpdateReviewDialogue(
                context,
                onTap: () async {
                  if (formKey.currentState!.validate()) {
                    if (homeController.category == null ||
                        homeController.category!.trim().isEmpty) {
                      CustomToast.show(
                        context,
                        title: 'Please select category',
                        isError: true,
                      );
                      return;
                    }
                    Navigator.pop(context); // Pop the confirmation dialog
                    await updateShopDetail();
                  } else {
                    Navigator.pop(context); // Pop the confirmation dialog
                    CustomToast.show(
                      context,
                      title: 'Please fill all required fields correctly',
                      isError: true,
                    );
                  }
                },
              );
            },
            action: TextButton(
              onPressed: () {
                context.pushNamed(AppRoutes.analytics);
              },
              child: Row(
                children: [
                  SvgPicture.asset(
                    AppIcons.eye,
                    height: 12,
                    colorFilter: ColorFilter.mode(
                      GenericColors.darkGreen,
                      BlendMode.srcIn,
                    ),
                  ),
                  BodyTextColors(
                    title: 'analytics',
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: GenericColors.darkGreen,
                    textDecoration: TextDecoration.underline,
                    decorationColor: GenericColors.darkGreen,
                  ),
                ],
              ),
            ),
          ),
          body: Form(
            key: formKey,
            child: ListView(
              padding: EdgeInsets.all(10),
              children: [
                Center(
                  child: GestureDetector(
                    onTap: () {
                      CustomImagePicker.showImagePicker(
                        context,
                        cameraOnTap: () {
                          _pickShopImage(ImageSource.camera);
                          Navigator.pop(context);
                        },
                        galleryOnTap: () {
                          _pickShopImage(ImageSource.gallery);
                          Navigator.pop(context);
                        },
                      );
                    },
                    child: Container(
                      height: 125,
                      width: 160,
                      decoration: BoxDecoration(
                        color: GenericColors.placeHolderGrey,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      clipBehavior: Clip.hardEdge,
                      child: ValueListenableBuilder(
                        valueListenable: shopImageNotifier,
                        builder: (context, file, _) {
                          if (file != null) {
                            return Image.file(
                              File(file.path),
                              fit: BoxFit.cover,
                            );
                          }
                          return CustomNetworkImage(
                            imageUrl: shopDetailData.shopImage ?? '',
                          );
                        },
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                CustomTextField(
                  controller: shopNameController,
                  maxLength: 35,
                  title: 'Shop Name / Business Name',
                  hintText: 'Enter shop name / business name or service name',
                  inputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter shop name";
                    }
                    return null;
                  },
                  suffixWidget: Container(
                    height: 30,
                    width: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: GenericColors.borderGrey),
                    ),
                    child: Center(
                      child: IconButton(
                        onPressed: () async {
                          CustomDialogues().showDeleteConfirmDialog(
                            context,
                            onTap: () async {
                              await deleteShop(shopId: shopDetailData.id ?? 0);
                            },
                          );
                        },
                        icon: Icon(
                          Icons.delete,
                          color: GenericColors.darkRed,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 15),
                CustomTextFieldContainer(
                  title: 'Category / Service / Product',
                  child: CategoryChipSelection(
                    categories: homeController.categories,
                    selectedCategory: homeController.category,
                    onSelected: (cat) {
                      homeController.setSelectedCategory = cat;
                    },
                    onDelete: (cat) async {
                      homeController.removeCategoryLocally(cat);
                      final response = await homeController.deleteCategory(
                        categoryName: cat,
                      );
                      if (!context.mounted) return;
                      if (response.status != Status.COMPLETED) {
                        await homeController.getHome();
                        if (!context.mounted) return;
                        ExceptionHandler.handleUiException(
                          context: context,
                          status: response.status,
                          message: response.message,
                        );
                      }
                    },
                    onAddCustom: () async {
                      await CategoryDialogue().showAddCategoryDialogue(context);
                    },
                  ),
                ),
                SizedBox(height: 15),
                CustomTextField(
                  controller: locationController,
                  title: 'Location',
                  hintText: 'Drop Your Location',
                  isReadOnly: true,
                  inputAction: TextInputAction.done,
                  onTap: () async {
                    final result = await context.pushNamed(
                      AppRoutes.enterLocation,
                    );
                    if (result != null && result is Map) {
                      final String address = result['address'] as String;
                      locationController.text = address;
                    }
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter shop address";
                    }
                    return null;
                  },
                ),
                SizedBox(height: 15),
                CustomTextField(
                  controller: descriptionController,
                  title: 'Description',
                  maxLength: 200,
                  hintText:
                      'Describe about the product you\'re selling..or the service you\'re providing',
                  inputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter description";
                    }
                    return null;
                  },
                ),
                SizedBox(height: 15),
                CustomTextField(
                  controller: websiteLinkController,
                  title: 'Website Link (optional)',
                  hintText: 'Enter website link',
                  inputAction: TextInputAction.next,
                ),
                SizedBox(height: 15),
                CustomTextField(
                  controller: phoneNumberController,
                  title: 'Register Mobile',
                  hintText: 'Enter register mobile',
                  inputType: TextInputType.number,
                  maxLength: 10,
                  isReadOnly: true,
                  textCapitalization: TextCapitalization.none,
                  inputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter register mobile";
                    }
                    return null;
                  },
                ),
                SizedBox(height: 15),
                CustomTextField(
                  controller: whatsAppNumberController,
                  title: 'WhatsApp Number',
                  hintText: 'Enter whatsapp number',
                  inputType: TextInputType.number,
                  isSameRegisterNumber: true,
                  maxLength: 10,
                  isActive: profileController.isActiveWhatsappNumber,
                  onChanged: (value) {
                    profileController.setIsActiveWhatsappNumber = value!;
                    if (value) {
                      whatsAppNumberController.text =
                          SessionManager.getMobile() ?? '';
                    } else {
                      whatsAppNumberController.clear();
                    }
                  },
                  inputAction: TextInputAction.next,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter whatsapp number";
                    }
                    if (value.trim().length != 10) {
                      return "Please enter 10 digit whatsapp number";
                    }
                    return null;
                  },
                ),
                SizedBox(height: 15),
                CustomTextField(
                  controller: shopNumberController,
                  isSameRegisterNumber: true,
                  inputType: TextInputType.number,
                  maxLength: 10,
                  isActive: profileController.isActive,
                  onChanged: (value) {
                    profileController.setIsActive = value!;
                    if (value) {
                      shopNumberController.text =
                          SessionManager.getMobile() ?? '';
                    } else {
                      shopNumberController.clear();
                    }
                  },
                  title: 'Public/Shop Contact Number',
                  hintText: 'Enter shop contact number',
                  inputAction: TextInputAction.done,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Please enter shop contact number";
                    }
                    if (value.trim().length != 10) {
                      return "Please enter 10 digit phone number";
                    }
                    return null;
                  },
                ),
                SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: CustomTextField(
                        controller: openTimeController,
                        title: 'Open time',
                        suffixIcon: CupertinoIcons.clock,
                        inputAction: TextInputAction.done,
                        hintText: 'Select time',
                        isReadOnly: true,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Please select open time";
                          }
                          return null;
                        },
                        onTap: () async {
                          TimeOfDay? pickedTime =
                              await CustomTimePicker.showScrollableTimePicker(
                                context,
                              );
                          if (pickedTime != null) {
                            openTimeController.text = formatTimeOfDay(
                              pickedTime,
                            );
                          }
                        },
                      ),
                    ),
                    SizedBox(width: 20),
                    Expanded(
                      child: CustomTextField(
                        controller: closeTimeController,
                        suffixIcon: CupertinoIcons.clock,
                        title: 'Close time',
                        hintText: 'Select time',
                        inputAction: TextInputAction.done,
                        isReadOnly: true,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Please select close time";
                          }
                          return null;
                        },
                        onTap: () async {
                          TimeOfDay? pickedTime =
                              await CustomTimePicker.showScrollableTimePicker(
                                context,
                              );
                          if (pickedTime != null) {
                            closeTimeController.text = formatTimeOfDay(
                              pickedTime,
                            );
                          }
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 15),
                CustomContainer(
                  title: 'Upload Photo (You can upto 4 photos)',
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: ValueListenableBuilder<Map<String, File?>>(
                      valueListenable: shopImagesNotifier,
                      builder: (context, map, child) {
                        final file1 = map["photo1"];
                        final file2 = map["photo2"];
                        final file3 = map["photo3"];
                        final file4 = map["photo4"];
                        return Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: PhotoContainer(
                                    image: profileController.shopImages[0],
                                    file: file1,
                                    clearOnTap: () {
                                      profileController.removeShopImageAt(0);
                                      removeImage('photo1');
                                      deleteShopImage(
                                        shopId: shopDetailData.id!,
                                        input: 'image1',
                                      );
                                    },
                                    onTap: () {
                                      CustomImagePicker.showImagePicker(
                                        context,
                                        cameraOnTap: () {
                                          _pickImage(
                                            'photo1',
                                            ImageSource.camera,
                                          );
                                          Navigator.pop(context);
                                        },
                                        galleryOnTap: () {
                                          _pickImage(
                                            'photo1',
                                            ImageSource.gallery,
                                          );
                                          Navigator.pop(context);
                                        },
                                      );
                                    },
                                  ),
                                ),
                                SizedBox(width: 15),
                                Expanded(
                                  child: PhotoContainer(
                                    image: profileController.shopImages[1],
                                    file: file2,
                                    clearOnTap: () {
                                      profileController.removeShopImageAt(1);
                                      removeImage('photo2');
                                      deleteShopImage(
                                        shopId: shopDetailData.id!,
                                        input: 'image2',
                                      );
                                    },
                                    onTap: () {
                                      CustomImagePicker.showImagePicker(
                                        context,
                                        cameraOnTap: () {
                                          _pickImage(
                                            'photo2',
                                            ImageSource.camera,
                                          );
                                          Navigator.pop(context);
                                        },
                                        galleryOnTap: () {
                                          _pickImage(
                                            'photo2',
                                            ImageSource.gallery,
                                          );
                                          Navigator.pop(context);
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: PhotoContainer(
                                    image: profileController.shopImages[2],
                                    file: file3,
                                    clearOnTap: () {
                                      profileController.removeShopImageAt(2);
                                      removeImage('photo3');
                                      deleteShopImage(
                                        shopId: shopDetailData.id!,
                                        input: 'image3',
                                      );
                                    },
                                    onTap: () {
                                      CustomImagePicker.showImagePicker(
                                        context,
                                        cameraOnTap: () {
                                          _pickImage(
                                            'photo3',
                                            ImageSource.camera,
                                          );
                                          Navigator.pop(context);
                                        },
                                        galleryOnTap: () {
                                          _pickImage(
                                            'photo3',
                                            ImageSource.gallery,
                                          );
                                          Navigator.pop(context);
                                        },
                                      );
                                    },
                                  ),
                                ),
                                SizedBox(width: 15),
                                Expanded(
                                  child: PhotoContainer(
                                    image: profileController.shopImages[3],
                                    file: file4,
                                    clearOnTap: () {
                                      profileController.removeShopImageAt(3);
                                      removeImage('photo4');
                                      deleteShopImage(
                                        shopId: shopDetailData.id!,
                                        input: 'image4',
                                      );
                                    },
                                    onTap: () {
                                      CustomImagePicker.showImagePicker(
                                        context,
                                        cameraOnTap: () {
                                          _pickImage(
                                            'photo4',
                                            ImageSource.camera,
                                          );
                                          Navigator.pop(context);
                                        },
                                        galleryOnTap: () {
                                          _pickImage(
                                            'photo4',
                                            ImageSource.gallery,
                                          );
                                          Navigator.pop(context);
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                SizedBox(height: 30),
                profileController.apiResponse.status == Status.LOADING
                    ? ButtonProgressBar()
                    : CustomFullButton(
                        title: 'Update Shop details',
                        isDialogue: true,
                        onTap: () async {
                          if (formKey.currentState!.validate()) {
                            if (shopNameController.text.isEmpty) {
                              CustomToast.show(
                                context,
                                title: 'Please enter shop name',
                                isError: true,
                              );
                              return;
                            }
                            if (homeController.category == null ||
                                homeController.category!.trim().isEmpty) {
                              CustomToast.show(
                                context,
                                title: 'Please select category',
                                isError: true,
                              );
                              return;
                            }
                            await updateShopDetail();
                          }
                        },
                      ),
                SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void removeImage(String photoKey) {
    shopImagesNotifier.value = {...shopImagesNotifier.value, photoKey: null};
  }

  Future<void> _pickImage(String photoKey, ImageSource source) async {
    final picker = ImagePicker();
    try {
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        final croppedFile = await CustomImageCropper.cropImage(pickedFile.path);
        if (croppedFile != null) {
          shopImagesNotifier.value = {
            ...shopImagesNotifier.value,
            photoKey: File(croppedFile.path),
          };
        }
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }

  Future<void> _pickShopImage(ImageSource source) async {
    final picker = ImagePicker();
    try {
      final pickedFile = await picker.pickImage(source: source);
      if (pickedFile != null) {
        final croppedFile = await CustomImageCropper.cropImage(pickedFile.path);
        if (croppedFile != null) {
          shopImageNotifier.value = File(croppedFile.path);
        }
      }
    } catch (e) {
      debugPrint("Error picking image: $e");
    }
  }
}
