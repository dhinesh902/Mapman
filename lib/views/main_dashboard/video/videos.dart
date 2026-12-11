import 'dart:ui';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:mapman/controller/profile_controller.dart';
import 'package:mapman/controller/video_controller.dart';
import 'package:mapman/model/shop_detail_model.dart';
import 'package:mapman/model/video_model.dart';
import 'package:mapman/routes/api_routes.dart';
import 'package:mapman/routes/app_routes.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/utils/constants/enums.dart';
import 'package:mapman/utils/constants/images.dart';
import 'package:mapman/utils/constants/text_styles.dart';
import 'package:mapman/utils/extensions/string_extensions.dart';
import 'package:mapman/utils/handlers/api_exception.dart';
import 'package:mapman/utils/storage/session_manager.dart';
import 'package:mapman/views/main_dashboard/video/my_videos.dart';
import 'package:mapman/views/widgets/custom_snackbar.dart';
import 'package:mapman/views/widgets/login_bottom_sheet.dart';
import 'package:mapman/views/widgets/skeleton_widgets.dart';
import 'package:mapman/views/widgets/looped_media_preview.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:provider/provider.dart';

class Videos extends StatefulWidget {
  const Videos({super.key});

  @override
  State<Videos> createState() => _VideosState();
}

class _VideosState extends State<Videos> {
  late VideoController videoController;
  ShopDetailData? selectedShop;

  List<CategoryVideosData> categoryVideos = [];

  @override
  void initState() {
    videoController = context.read<VideoController>();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final token = SessionManager.getToken();
        final hasToken = token != null && token.isNotEmpty;

        if (hasToken && videoController.currentVideoIndex == 1) {
          await getMyVideos();
        }
        if (videoController.currentVideoIndex == 0) {
          await getCategoryVideos();
        }
        if (hasToken) {
          await videoController.getVideoPoints();
        }
      } catch (e) {
        debugPrint('Error in Videos initState: $e');
      }
    });
    super.initState();
  }

  Future<void> getMyVideos({int? shopId}) async {
    int? finalShopId = shopId;
    if (finalShopId == null) {
      final shops = context.read<ProfileController>().shopListData.data ?? [];
      if (shops.isNotEmpty) {
        finalShopId = videoController.myVideosShopId ?? shops.first.id;
      }
    }

    final response = await videoController.getMyVideos(shopId: finalShopId);
    if (!mounted) return;
    if (response.status == Status.ERROR) {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  Future<void> getCategoryVideos() async {
    final response = await videoController.getCategoryVideos();
    if (!mounted) return;
    if (response.status == Status.ERROR) {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  Future<void> getAllVideos({required String category}) async {
    final response = await videoController.getAllVideos(category: category);
    if (!mounted) return;
    if (response.status == Status.ERROR) {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    videoController = context.watch<VideoController>();
    final shops = context.watch<ProfileController>().shopListData.data ?? [];
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackgroundDark,
      body: SizedBox(
        height: MediaQuery.of(context).size.height,
        child: Column(
          children: [
            Container(
              height: 100,
              clipBehavior: Clip.hardEdge,
              decoration: videoController.currentVideoIndex == 1
                  ? BoxDecoration(
                      borderRadius: BorderRadius.only(
                        bottomRight: Radius.circular(30),
                        bottomLeft: Radius.circular(30),
                      ),
                      color: AppColors.scaffoldBackgroundDark,
                    )
                  : BoxDecoration(
                      borderRadius: BorderRadius.only(
                        bottomRight: Radius.circular(30),
                        bottomLeft: Radius.circular(30),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [AppColors.lightViolet, AppColors.violet],
                      ),
                    ),
              padding: EdgeInsets.only(top: 40),
              child: Row(
                children: [
                  Container(
                    height: 40,
                    width: 220,
                    margin: const EdgeInsets.fromLTRB(15, 0, 15, 15),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: AppColors.bgGrey, // background for outer
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: VideoHeadingContainer(
                            title: 'All Videos',
                            icon: AppIcons.p24,
                            isActive: videoController.currentVideoIndex == 0,
                            isLeft: true,
                            isVideo: true,
                            onTap: () async {
                              videoController.setCurrentVideoIndex = 0;
                              await getCategoryVideos();
                            },
                          ),
                        ),
                        Expanded(
                          child: VideoHeadingContainer(
                            title: 'My Videos',
                            icon: AppIcons.videoAppP,
                            isActive: videoController.currentVideoIndex == 1,
                            isLeft: false,
                            isVideo: true,
                            onTap: () async {
                              final token = SessionManager.getToken();
                              if (token != null && token.isNotEmpty) {
                                videoController.setCurrentVideoIndex = 1;
                                await getMyVideos();
                              } else {
                                LoginBottomSheet.showLoginBottomSheet(context);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  Spacer(),
                  // GestureDetector(
                  //   onTap: () {
                  //     final token = SessionManager.getToken();
                  //     if (token == null || token.isEmpty) {
                  //       LoginBottomSheet.showLoginBottomSheet(context);
                  //     } else {
                  //       VideoDialogues().showRewardsDialogue(
                  //         context,
                  //         isEarnCoins: true,
                  //       );
                  //     }
                  //   },
                  //   child: Container(
                  //     height: 40,
                  //     width: 90,
                  //     margin: EdgeInsets.only(bottom: 15),
                  //     decoration: BoxDecoration(
                  //       color: AppColors.scaffoldBackground,
                  //       border: Border.all(color: GenericColors.darkYellow),
                  //       borderRadius: BorderRadiusGeometry.circular(20),
                  //     ),
                  //     child: Stack(
                  //       alignment: Alignment.center,
                  //       children: [
                  //         Row(
                  //           mainAxisAlignment: MainAxisAlignment.center,
                  //           children: [
                  //             Image.asset(
                  //               AppIcons.rupeeCoinP,
                  //               height: 34,
                  //               width: 34,
                  //             ),
                  //             SizedBox(width: 5),
                  //             Builder(
                  //               builder: (context) {
                  //                 final token = SessionManager.getToken();
                  //                 if (token == null || token.isEmpty) {
                  //                   return HeaderTextBlack(
                  //                     title: '0',
                  //                     fontSize: 16,
                  //                     fontWeight: FontWeight.w300,
                  //                   );
                  //                 }
                  //                 if (videoController.coinResponse.status ==
                  //                         Status.INITIAL ||
                  //                     videoController.coinResponse.status ==
                  //                         Status.LOADING) {
                  //                   return HeaderTextBlack(
                  //                     title: '...',
                  //                     fontSize: 16,
                  //                     fontWeight: FontWeight.w300,
                  //                   );
                  //                 }
                  //                 return HeaderTextBlack(
                  //                   title:
                  //                       '${videoController.coinResponse.data ?? 0}',
                  //                   fontSize: 16,
                  //                   fontWeight: FontWeight.w300,
                  //                 );
                  //               },
                  //             ),
                  //           ],
                  //         ),
                  //         Positioned(
                  //           top: 0,
                  //           left: 0,
                  //           right: 0,
                  //           child: Center(
                  //             child: Lottie.asset(AppAnimations.confetti),
                  //           ),
                  //         ),
                  //       ],
                  //     ),
                  //   ),
                  // ),
                  SizedBox(width: 10),
                ],
              ),
            ),

            /// ALL VIDEOS
            if (videoController.currentVideoIndex == 0) ...[
              SizedBox(height: 15),
              Expanded(
                child: Builder(
                  builder: (context) {
                    final isLoading =
                        videoController.categoryVideoData.status ==
                            Status.INITIAL ||
                        videoController.categoryVideoData.status ==
                            Status.LOADING;

                    if (videoController.categoryVideoData.status ==
                        Status.ERROR) {
                      return CustomErrorTextWidget(
                        title: '${videoController.categoryVideoData.message}',
                      );
                    }

                    final dataList = isLoading
                        ? List.generate(
                            6,
                            (index) => CategoryVideosData(
                              id: index,
                              categoryName: 'Category $index',
                              categoryVideo: '',
                            ),
                          )
                        : (videoController.categoryVideoData.data ?? []);

                    categoryVideos = [...dataList];
                    if (!isLoading) {
                      categoryVideos.sort((a, b) {
                        final aIsOthers =
                            (a.categoryName ?? '').toLowerCase() == 'others';
                        final bIsOthers =
                            (b.categoryName ?? '').toLowerCase() == 'others';

                        if (aIsOthers && !bIsOthers) return 1;
                        if (!aIsOthers && bIsOthers) return -1;

                        return 0;
                      });
                    }

                    return Skeletonizer(
                      enabled: isLoading,
                      child: isLoading
                          ? const VideosSkeleton(isMyVideos: false)
                          : AllVideosCard(categoryVideoData: categoryVideos),
                    );
                  },
                ),
              ),
            ],

            /// MY VIDEOS
            if (videoController.currentVideoIndex == 1) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 10, right: 10, left: 10),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    gradient: const LinearGradient(
                      colors: [Colors.white, Color(0xFFF4FFF5)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(
                      color: const Color(0xFF4CAF50).withValues(alpha: .18),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF4CAF50).withValues(alpha: .10),
                        blurRadius: 15,
                        spreadRadius: 1,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton2<ShopDetailData>(
                      isExpanded: true,
                      hint: Row(
                        children: [
                          Icon(
                            Icons.storefront_outlined,
                            color: const Color(0xFF4CAF50),
                            size: 20,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Select shop to filter videos',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkText.withValues(alpha: .7),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      items: shops.map((item) {
                        return DropdownMenuItem<ShopDetailData>(
                          value: item,
                          child: Row(
                            children: [
                              Icon(
                                Icons.store,
                                color: const Color(0xFF4CAF50),
                                size: 18,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item.shopName?.capitalize() ?? '',
                                  style: AppTextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.darkText,
                                  ).textStyle,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                      value: () {
                        if (videoController.myVideosShopId != null &&
                            shops.isNotEmpty) {
                          final idx = shops.indexWhere(
                            (s) => s.id == videoController.myVideosShopId,
                          );
                          if (idx != -1) return shops[idx];
                        }
                        return selectedShop;
                      }(),
                      onChanged: (value) async {
                        if (mounted && value != null) {
                          setState(() => selectedShop = value);
                          await context.read<VideoController>().getMyVideos(
                            shopId: value.id,
                          );
                        }
                      },
                      buttonStyleData: ButtonStyleData(
                        height: 55,
                        padding: const EdgeInsets.only(left: 15, right: 15),
                        elevation: 0,
                      ),
                      iconStyleData: IconStyleData(
                        icon: Icon(Icons.keyboard_arrow_down_rounded),
                        iconSize: 24,
                        iconEnabledColor: AppColors.darkText,
                        iconDisabledColor: AppColors.darkText.withValues(
                          alpha: .5,
                        ),
                      ),
                      dropdownStyleData: DropdownStyleData(
                        maxHeight: 250,
                        padding: EdgeInsets.zero,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(15),
                          color: Colors.white,
                          border: Border.all(
                            color: const Color(
                              0xFF4CAF50,
                            ).withValues(alpha: .18),
                            width: 2,
                          ),
                        ),
                        offset: const Offset(0, -5),
                      ),
                      menuItemStyleData: const MenuItemStyleData(
                        height: 50,
                        padding: EdgeInsets.symmetric(horizontal: 15),
                      ),
                    ),
                  ),
                ),
              ),
              Builder(
                builder: (context) {
                  final isLoading =
                      videoController.myVideosData.status == Status.INITIAL ||
                      videoController.myVideosData.status == Status.LOADING;

                  if (videoController.myVideosData.status == Status.ERROR) {
                    return CustomErrorTextWidget(
                      title: '${videoController.myVideosData.message}',
                    );
                  }

                  final videoData = isLoading
                      ? List.generate(
                          4,
                          (index) => VideosData(
                            id: index,
                            videoTitle: 'Video Title $index',
                            thumbnail: '',
                            views: 100,
                            viewCount: 100,
                            watched: false,
                          ),
                        )
                      : (videoController.myVideosData.data ?? []);

                  if (videoData.isEmpty && !isLoading) {
                    return NoVideoContainer();
                  }

                  return Flexible(
                    child: Skeletonizer(
                      enabled: isLoading,
                      child: isLoading
                          ? const VideosSkeleton(isMyVideos: true)
                          : Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      HeaderTextBlack(
                                        title:
                                            'Total Videos (${videoData.length})',
                                        fontSize: 18,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      InkWell(
                                        onTap: isLoading
                                            ? null
                                            : () {
                                                context.pushNamed(
                                                  AppRoutes.uploadVideo,
                                                  extra: VideosData(),
                                                );
                                              },
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SvgPicture.asset(AppIcons.upload),
                                            BodyTextColors(
                                              title: 'Upload ',
                                              fontSize: 14,
                                              fontWeight: FontWeight.w300,
                                              color: GenericColors.darkGreen,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 15),
                                Flexible(child: MyVideos(myVideos: videoData)),
                              ],
                            ),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class VideoHeadingContainer extends StatelessWidget {
  const VideoHeadingContainer({
    super.key,
    required this.title,
    required this.icon,
    required this.isActive,
    required this.isLeft,
    required this.onTap,
    this.isVideo = false,
  });

  final String title, icon;
  final bool isActive;
  final bool isLeft;
  final VoidCallback onTap;
  final bool isVideo;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: isVideo ? 40 : 44,
        decoration: BoxDecoration(
          color: isActive ? GenericColors.darkBlue : AppColors.whiteText,
          border: Border.all(color: AppColors.whiteText, width: 3),
          borderRadius: BorderRadius.horizontal(
            left: Radius.circular(isLeft ? 50 : 0),
            right: Radius.circular(isLeft ? 0 : 50),
          ),
          boxShadow: [
            BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 0),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(icon, height: 16, width: 16),
            const SizedBox(width: 10),
            BodyTextColors(
              title: title,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isActive ? AppColors.whiteText : AppColors.darkText,
            ),
          ],
        ),
      ),
    );
  }
}

// class AllVideosCard extends StatelessWidget {
//   const AllVideosCard({super.key, required this.categoryVideoData});
//
//   final List<CategoryVideosData> categoryVideoData;
//
//   @override
//   Widget build(BuildContext context) {
//     return GridView.builder(
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 2,
//         mainAxisExtent: 206,
//         crossAxisSpacing: 10,
//         mainAxisSpacing: 10,
//       ),
//       padding: const EdgeInsets.fromLTRB(10, 0, 10, 100),
//       itemCount: categoryVideoData.length,
//       itemBuilder: (context, index) {
//         return InkWell(
//           onTap: () async {
//             context.read<VideoController>().setSelectedCategory =
//                 categoryVideoData[index].categoryName?.capitalize() ?? '';
//             context.pushNamed(AppRoutes.allVideos);
//           },
//           child: Container(
//             clipBehavior: Clip.hardEdge,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(10),
//               color: AppColors.scaffoldBackgroundDark,
//             ),
//             child: Column(
//               children: [
//                 SizedBox(
//                   height: 163,
//                   child: Stack(
//                     children: [
//                       CustomNetworkImage(
//                         imageUrl:
//                             (categoryVideoData[index].categoryVideo ?? ''),
//                       ),
//                       Positioned.fill(
//                         child: Center(
//                           child: VideoPausePlayCircleContainer(
//                             icon: Icons.play_arrow,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Container(
//                   height: 43,
//                   color: Colors.black,
//                   child: Center(
//                     child: BodyTextColors(
//                       title:
//                           categoryVideoData[index].categoryName?.capitalize() ??
//                           '',
//                       fontSize: 16,
//                       fontWeight: FontWeight.w500,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// class AllVideosCard extends StatelessWidget {
//   const AllVideosCard({super.key, required this.categoryVideoData});
//
//   final List<CategoryVideosData> categoryVideoData;
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(10, 0, 10, 100),
//       child: SingleChildScrollView(
//         child: StaggeredGrid.count(
//           crossAxisCount: 4,
//           mainAxisSpacing: 5,
//           crossAxisSpacing: 5,
//           children: List.generate(categoryVideoData.length, (index) {
//             int row = index ~/ 2; // each row has 2 items
//             bool isEvenRow = row % 2 == 0;
//
//             bool isBigTile =
//                 (isEvenRow && index % 2 == 0) || // left big
//                     (!isEvenRow && index % 2 == 1);  // right big
//
//             return StaggeredGridTile.count(
//               crossAxisCellCount: isBigTile ? 3 : 1,
//               mainAxisCellCount: 2,
//               child: InkWell(
//                 onTap: () {
//                   context.read<VideoController>().setSelectedCategory =
//                       categoryVideoData[index].categoryName?.capitalize() ?? '';
//                   context.pushNamed(AppRoutes.allVideos);
//                 },
//                 child: Container(
//                   clipBehavior: Clip.hardEdge,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(5),
//                   ),
//                   child: Stack(
//                     children: [
//                       /// IMAGE
//                       Positioned.fill(
//                         child: CustomNetworkImage(
//                           imageUrl:
//                               categoryVideoData[index].categoryVideo ?? '',
//                         ),
//                       ),
//
//                       /// GRADIENT
//                       Positioned.fill(
//                         child: DecoratedBox(
//                           decoration: BoxDecoration(
//                             gradient: LinearGradient(
//                               begin: Alignment.topCenter,
//                               end: Alignment.bottomCenter,
//                               colors: [
//                                 Colors.transparent,
//                                 AppColors.darkText.withValues(alpha: 0.05),
//                                 AppColors.darkText.withValues(alpha: 0.3),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//
//                       /// TEXT
//                       Center(
//                         child: ClipRRect(
//                           borderRadius: BorderRadius.circular(20),
//                           child: BackdropFilter(
//                             filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
//                             child: Container(
//                               padding: const EdgeInsets.symmetric(
//                                 horizontal: 14,
//                                 vertical: 4,
//                               ),
//                               decoration: BoxDecoration(
//                                 color: Colors.white.withValues(alpha: .25),
//                                 borderRadius: BorderRadius.circular(20),
//                                 border: Border.all(
//                                   color: Colors.white.withValues(alpha: .2),
//                                   width: 1,
//                                 ),
//                               ),
//                               child: BodyTextColors(
//                                 title:
//                                     categoryVideoData[index].categoryName
//                                         ?.capitalize() ??
//                                     '',
//                                 color: AppColors.whiteText,
//                                 fontSize: 13,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             );
//           }),
//         ),
//       ),
//     );
//   }
// }

class AllVideosCard extends StatefulWidget {
  const AllVideosCard({super.key, required this.categoryVideoData});

  final List<CategoryVideosData> categoryVideoData;

  @override
  State<AllVideosCard> createState() => _AllVideosCardState();
}

class _AllVideosCardState extends State<AllVideosCard> {
  late List<_RowData> _rows;

  @override
  void initState() {
    super.initState();
    _groupItems();
  }

  @override
  void didUpdateWidget(covariant AllVideosCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.categoryVideoData != widget.categoryVideoData) {
      _groupItems();
    }
  }

  void _groupItems() {
    _rows = [];
    int i = 0;
    int row = 0;

    while (i < widget.categoryVideoData.length) {
      bool isOddRow = row % 2 == 0;

      if (isOddRow) {
        bool isLeftBig = (row ~/ 2) % 3 == 0;
        int leftIdx = i;
        i++;
        int? rightIdx;
        if (i < widget.categoryVideoData.length) {
          rightIdx = i;
          i++;
        }
        _rows.add(
          _RowData(
            isSingle: false,
            isLeftBig: isLeftBig,
            leftIndex: leftIdx,
            rightIndex: rightIdx,
          ),
        );
      } else {
        _rows.add(_RowData(isSingle: true, isLeftBig: false, leftIndex: i));
        i++;
      }
      row++;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_rows.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: 100),
        itemCount: _rows.length,
        separatorBuilder: (context, index) => const SizedBox(height: 2),
        itemBuilder: (context, index) {
          final rowData = _rows[index];
          return AspectRatio(
            aspectRatio: 2.0,
            child: rowData.isSingle
                ? _buildItem(context, rowData.leftIndex)
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: rowData.isLeftBig ? 3 : 1,
                        child: _buildItem(context, rowData.leftIndex),
                      ),
                      const SizedBox(width: 2),
                      Expanded(
                        flex: rowData.isLeftBig ? 1 : 3,
                        child: rowData.rightIndex != null
                            ? _buildItem(context, rowData.rightIndex!)
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
          );
        },
      ),
    );
  }

  Widget _buildItem(BuildContext context, int index) {
    final data = widget.categoryVideoData[index];
    final String videoPath = data.categoryVideo ?? '';
    final String videoUrl = videoPath.startsWith('http')
        ? videoPath
        : '${ApiRoutes.baseUrl}$videoPath';

    return InkWell(
      onTap: () {
        final token = SessionManager.getToken();
        if (token != null) {
          context.read<VideoController>().setSelectedCategory =
              data.categoryName?.capitalize() ?? '';
          context.pushNamed(AppRoutes.allVideos);
        } else {
          LoginBottomSheet.showLoginBottomSheet(context);
        }
      },
      child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(5)),
        child: Stack(
          children: [
            Positioned.fill(
              child: LoopedMediaPreview(
                mediaUrl: videoUrl,
                placeholder: Container(
                  color: GenericColors.placeHolderGrey,
                  child: Center(
                    child: SvgPicture.asset(
                      AppIcons.galleryPlaceholder,
                      height: 36,
                    ),
                  ),
                ),
              ),
            ),

            /// GLASS TEXT
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: BodyTextColors(
                      title: data.categoryName?.capitalize() ?? '',
                      color: AppColors.whiteText,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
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

class _RowData {
  final bool isSingle;
  final bool isLeftBig;
  final int leftIndex;
  final int? rightIndex;

  _RowData({
    required this.isSingle,
    required this.isLeftBig,
    required this.leftIndex,
    this.rightIndex,
  });
}
