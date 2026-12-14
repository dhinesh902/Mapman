import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mapman/controller/home_controller.dart';
import 'package:mapman/model/notification_model.dart';
import 'package:mapman/model/video_model.dart';
import 'package:mapman/routes/app_routes.dart';
import 'package:mapman/utils/constants/color_constants.dart';
import 'package:mapman/utils/constants/enums.dart';
import 'package:mapman/utils/constants/images.dart';
import 'package:mapman/utils/constants/keys.dart';
import 'package:mapman/utils/constants/text_styles.dart';
import 'package:mapman/utils/extensions/string_extensions.dart';
import 'package:mapman/utils/handlers/api_exception.dart';
import 'package:mapman/utils/storage/session_manager.dart';
import 'package:mapman/views/main_dashboard/profile/add_shop_detail.dart';
import 'package:mapman/views/widgets/action_bar.dart';
import 'package:mapman/views/widgets/custom_containers.dart';
import 'package:mapman/views/widgets/custom_image.dart';
import 'package:mapman/views/widgets/custom_snackbar.dart';
import 'package:mapman/views/widgets/login_bottom_sheet.dart';
import 'package:mapman/views/widgets/skeleton_widgets.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:provider/provider.dart';

class Notifications extends StatefulWidget {
  const Notifications({super.key});

  @override
  State<Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<Notifications> {
  final ScrollController _scrollController = ScrollController();

  late HomeController homeController;

  @override
  void initState() {
    super.initState();

    homeController = context.read<HomeController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      homeController.resetPagination();
      _getInitialNotifications();
    });
  }

  Future<void> _getInitialNotifications() async {
    final response = await homeController.getNotifications();
    await homeController.getNotificationCount();

    if (!mounted) return;

    if (response.status == Status.ERROR) {
      ExceptionHandler.handleUiException(
        context: context,
        status: response.status,
        message: response.message,
      );
    }
  }

  Future<void> getNotificationOpenStatus({required int notificationId}) async {
    final response = await homeController.getNotificationOpenStatus(
      notificationId: notificationId,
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

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final homeController = context.watch<HomeController>();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackgroundDark,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.only(
                  bottomRight: Radius.circular(50),
                  bottomLeft: Radius.circular(50),
                ),
              ),
              clipBehavior: Clip.hardEdge,
              child: Image.asset(
                AppIcons.notificationTopCardP,
                fit: BoxFit.cover,
              ),
            ),
          ),

          Positioned.fill(
            child: SafeArea(
              child: Column(
                children: [
                  ActionBarComponent(
                    title: 'Notifications',
                    action: IconButton(
                      onPressed: () {
                        context.pushNamed(AppRoutes.notificationSettings);
                      },
                      icon: const Icon(
                        Icons.settings,
                        size: 24,
                        color: AppColors.whiteText,
                      ),
                    ),
                  ),

                  const TopPromoBanner(),
                  const SizedBox(height: 15),

                  Flexible(
                    child: Builder(
                      builder: (context) {
                        final isLoading =
                            homeController.notificationsData.status ==
                                Status.INITIAL ||
                            homeController.notificationsData.status ==
                                Status.LOADING;

                        if (homeController.notificationsData.status ==
                            Status.ERROR) {
                          return CustomErrorTextWidget(
                            title:
                                homeController.notificationsData.message ?? '',
                          );
                        }

                        final notifications = isLoading
                            ? List.generate(
                                6,
                                (index) => NotificationsData(
                                  id: index,
                                  msgTitle: 'Mock Notification Title $index',
                                  msgDesc:
                                      'This is a description of the mock notification $index.',
                                  msgImage: '',
                                  msgType: 'newShop',
                                  msgLink: '0',
                                  openStatus: 'notOpened',
                                  createdAt: '10 mins ago',
                                ),
                              )
                            : (homeController.notificationsData.data ?? []);
                        if (isLoading) {
                          return NotificationSkeleton();
                        }
                        if (notifications.isEmpty && !isLoading) {
                          return EmptyDataContainer(
                            children: [
                              Image.asset(
                                AppIcons.notificationEmptyP,
                                height: 130,
                                width: 130,
                              ),
                              const SizedBox(height: 20),
                              BodyTextColors(
                                title: 'You don’t have any notifications yet',
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                                textAlign: TextAlign.center,
                                color: AppColors.lightGreyHint,
                              ),
                            ],
                          );
                        }

                        return Skeletonizer(
                          enabled: isLoading,
                          child: NotificationListener<ScrollNotification>(
                            onNotification: (ScrollNotification scrollInfo) {
                              if (isLoading ||
                                  homeController.isFetchingMore ||
                                  !homeController.hasMoreData) {
                                return false;
                              }

                              final bool isAtBottom =
                                  scrollInfo.metrics.pixels >=
                                  scrollInfo.metrics.maxScrollExtent - 150;

                              if (scrollInfo is ScrollEndNotification &&
                                  isAtBottom) {
                                homeController.loadMoreNotifications();
                              }

                              return false;
                            },
                            child: ListView.builder(
                              controller: _scrollController,
                              padding: EdgeInsets.zero,
                              key: const PageStorageKey('notifications_list'),
                              itemCount:
                                  notifications.length +
                                  (homeController.isFetchingMore && !isLoading
                                      ? 1
                                      : 0),
                              itemBuilder: (context, index) {
                                if (index == notifications.length) {
                                  return const MoreLoadingContainer();
                                }

                                return NotificationCard(
                                  key: ValueKey(notifications[index].id),
                                  notificationsData: notifications[index],
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NotificationCard extends StatelessWidget {
  const NotificationCard({super.key, required this.notificationsData});

  final NotificationsData notificationsData;

  bool _isVideoFile(String? url) {
    if (url == null || url.isEmpty) return false;
    return url.toLowerCase().endsWith('.mp4') ||
        url.toLowerCase().endsWith('.mov') ||
        url.toLowerCase().endsWith('.avi');
  }

  Widget _buildNotificationImage(String imageUrl) {
    if (_isVideoFile(imageUrl)) {
      return CustomNetworkImage(imageUrl: '', isProfile: true);
    } else {
      return CustomNetworkImage(imageUrl: imageUrl, isProfile: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Update status locally immediately
        final controller = context.read<HomeController>();
        controller.updateNotificationStatusLocally(notificationsData.id ?? 0);

        // // Navigate to the appropriate screen
        // if (notificationsData.msgType == 'newShop') {
        //   context.pushNamed(
        //     AppRoutes.shopDetail,
        //     extra: int.parse(notificationsData.msgLink ?? '0'),
        //   );
        // } else {
        //   context.pushNamed(
        //     AppRoutes.notificationVideoScreen,
        //     extra: {
        //       Keys.notificationVideo: VideosData(
        //         id: int.parse('${notificationsData.msgLink ?? 0}'),
        //       ),
        //       Keys.isMyVideos: false,
        //     },
        //   );
        // }

        controller.getNotificationOpenStatus(
          notificationId: notificationsData.id ?? 0,
        );
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(10, 0, 10, 12),
        decoration: BoxDecoration(
          color: AppColors.scaffoldBackground,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 69,
              margin: EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                color: notificationsData.openStatus == 'notOpened'
                    ? GenericColors.darkRed
                    : GenericColors.darkGreen,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(4),
                  bottomRight: Radius.circular(4),
                ),
              ),
            ),
            Expanded(
              child: ListTile(
                contentPadding: const EdgeInsets.only(right: 10, left: 20),
                leading: Container(
                  height: 46,
                  width: 46,
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  clipBehavior: Clip.hardEdge,
                  child: _buildNotificationImage(
                    notificationsData.msgImage ?? '',
                  ),
                ),
                title: HeaderTextBlack(
                  title: notificationsData.msgTitle?.capitalize() ?? '',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Padding(
                  padding: EdgeInsets.only(top: 5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      BodyTextHint(
                        title: notificationsData.msgDesc?.capitalize() ?? '',
                        fontSize: 12,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        fontWeight: FontWeight.w400,
                      ),
                      SizedBox(height: 10),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(
                            CupertinoIcons.clock,
                            size: 14,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 3),
                          HeaderTextPrimary(
                            title: notificationsData.createdAt ?? '',
                            fontSize: 12,
                            fontWeight: FontWeight.w300,
                          ),
                        ],
                      ),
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

class TopPromoBanner extends StatelessWidget {
  const TopPromoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          Positioned.fill(
            child: Container(
              height: 81,
              margin: const EdgeInsets.fromLTRB(10, 20, 10, 0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                image: DecorationImage(
                  image: AssetImage(AppIcons.savedVideoBg),
                  fit: BoxFit.cover,
                ),
                color: AppColors.scaffoldBackground,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            right: 20,
            bottom: 0,
            child: Image.asset(
              AppIcons.notificationMan,
              height: 120,
              cacheWidth: 200,
            ),
          ),

          Positioned(
            left: 60,
            top: 30,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const HeaderTextPrimary(
                  title: 'Enroll shop owners',
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: 15),
                GestureDetector(
                  onTap: () async {
                    final shopId = SessionManager.getShopId();
                    final token = SessionManager.getToken();

                    if (token == null) {
                      await LoginBottomSheet.showLoginBottomSheet(context);
                      return;
                    }

                    if (shopId == null) {
                      await showAddShopDetail(context);
                    } else {
                      CustomToast.show(
                        context,
                        title: "You have already registered",
                      );
                    }
                  },
                  child: Container(
                    height: 24,
                    width: 91,
                    decoration: BoxDecoration(
                      color: AppColors.darkText,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Center(
                      child: BodyTextColors(
                        title: 'Register Now',
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
