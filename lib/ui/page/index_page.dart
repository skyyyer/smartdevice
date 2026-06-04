import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_instance/src/extension_instance.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:oktoast/oktoast.dart';
import 'package:smartdevice/ui/page/login_page.dart';
import 'package:smartdevice/ui/page/user_soft_page.dart';
import 'package:smartdevice/ui/style/font.dart';
import 'package:smartdevice/ui/view/base_dialog.dart';

import '../../resource/generated/assets.gen.dart';
import '../../utils/window_size.dart';
import '../../vm/main_vm.dart';
import '../style/color.dart';
import '../view/keep_alive_widget.dart';
import 'club_agreement_page.dart';
import 'home_page.dart';
import 'home_radar_page.dart';
import 'home_unkonw_page.dart';

class IndexPage extends StatefulWidget {
  IndexPage({super.key});

  @override
  State<IndexPage> createState() => _IndexPageState();
}

class _IndexPageState extends State<IndexPage>
    with SingleTickerProviderStateMixin {
  DateTime? lastPressedTime; //上一次的最后点击时间

  final vm = Get.find<MainVM>();
  
  // 滑动菜单相关
  late AnimationController _slideAnimationController;
  double _dragOffset = 0;
  bool _isMenuVisible = false;
  bool _isExitPromptVisible = false;
  bool _isSliding = false;
  
  // 阈值定义
  static const double MENU_TRIGGER = 50;      // 菜单触发距离
  static const double EXIT_TRIGGER = 130;     // 退出提示触发距离
  static const double MAX_DRAG = 180;         // 最大拖动距离

  final List<BottomNavigationBarItem> _bottomWidget = [
    BottomNavigationBarItem(
      activeIcon: Image.asset(
        Assets.images.indexRadarSelIcon.path,
        height: 24.w,
      ),
      icon: Image.asset(Assets.images.indexRadarIcon.path, height: 28.w),
      label: 'found'.tr,
    ),
    BottomNavigationBarItem(
      activeIcon: Image.asset(
        Assets.images.indexDevicesSelIcon.path,
        height: 24.w,
      ),
      icon: Image.asset(Assets.images.indexDevicesIcon.path, height: 28.w),
      label: 'square'.tr,
    ),
    BottomNavigationBarItem(
      activeIcon: Image.asset(
        Assets.images.indexUnkonwSelIcon.path,
        height: 24.w,
      ),
      icon: Image.asset(Assets.images.indexUnkonwIcon.path, height: 28.w),
      label: 'message'.tr,
      tooltip: 20.toString(),
    ),
  ];
  final List<Widget> _pages = [
    KeepAliveWrapper(child: HomePage()),
    KeepAliveWrapper(child: HomeRadarPage()),
    KeepAliveWrapper(child: HomeUnknowPage()),
  ];

  final GlobalKey<CurvedNavigationBarState> _bottomNavigationKey =
      GlobalKey();

  PageController pageController = PageController();

  var currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _slideAnimationController = AnimationController(
      duration: Duration(milliseconds: 400),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _slideAnimationController.dispose();
    pageController.dispose();
    super.dispose();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset = (_dragOffset - details.delta.dx).clamp(0, MAX_DRAG);
      _isMenuVisible = _dragOffset > 10;
      _isExitPromptVisible = _dragOffset > EXIT_TRIGGER;
      _slideAnimationController.value =
          (_dragOffset / MAX_DRAG).clamp(0, 1);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    final double velocity = -details.velocity.pixelsPerSecond.dx;

    if (_dragOffset > EXIT_TRIGGER) {
      // 触发退出逻辑
      _slideAnimationController.forward();
      _showExitConfirmation();
    } else if (_dragOffset > MENU_TRIGGER && velocity < 500) {
      // 保持菜单显示
      _slideAnimationController.forward();
      setState(() => _dragOffset = 70);
    } else if (velocity > 500) {
      // 快速滑动恢复
      _slideAnimationController.reverse();
      _resetDrag();
    } else {
      // 缓慢滑动则恢复到初始状态
      _slideAnimationController.reverse();
      _resetDrag();
    }
  }

  void _resetDrag() {
    setState(() {
      _dragOffset = 0;
      _isMenuVisible = false;
      _isExitPromptVisible = false;
      _isSliding = false;
    });
  }

  void _showExitConfirmation() {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      barrierDismissible: true,
      builder: (context) => ScaleTransition(
        scale: Tween<double>(begin: 0.8, end: 1.0).animate(
          CurvedAnimation(
            parent: ModalRoute.of(context)!.animation!,
            curve: Curves.elasticOut,
          ),
        ),
        child: AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
          title: Row(
            children: [
              Icon(Icons.exit_to_app, color: Colors.red),
              SizedBox(width: 12.w),
              Text('confirm_exit'.tr),
            ],
          ),
          content: Text('exit_confirm_msg'.tr),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _slideAnimationController.reverse();
                _resetDrag();
              },
              child: Text('cancel'.tr),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                SystemNavigator.pop();
              },
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: Text('confirm'.tr),
            ),
          ],
        ),
      ),
    ).then((_) {
      _resetDrag();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: mainBgColor,
      drawer: _buildDrawer(),
      resizeToAvoidBottomInset: false,
      bottomNavigationBar: BottomNavigationBar(
        key: _bottomNavigationKey,
        items: _bottomWidget,
        currentIndex: currentIndex,
        iconSize: 24.w,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: mainColor,
        unselectedItemColor: unselectColor,
        selectedFontSize: 10.w,
        unselectedFontSize: 10.w,
        elevation: 12.w,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        backgroundColor: cardBgWhite,
        onTap: (index) async {
          setState(() {
            currentIndex = index;
            pageController.animateToPage(
              index,
              curve: Curves.easeInOut,
              duration: const Duration(milliseconds: 200),
            );
          });
        },
      ),
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool, dynamic) async {
          if (bool) return;
          if (lastPressedTime == null ||
              DateTime.now().difference(lastPressedTime!) >
                  const Duration(seconds: 1)) {
            showToast('再按一次退出'.tr);
            EasyLoading.dismiss();
            // 两次点击间隔超过1秒则重新计时
            lastPressedTime = DateTime.now();
            return;
          }
          SystemNavigator.pop();
          debugPrint('$this dispose');
        },
        child: GestureDetector(
          onHorizontalDragUpdate: _handleDragUpdate,
          onHorizontalDragEnd: _handleDragEnd,
          child: Stack(
            children: [
              // === 主内容区域 ===
              PageView(
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (index) {
                  final CurvedNavigationBarState? navBarState =
                      _bottomNavigationKey.currentState;
                  navBarState?.setPage(index);
                  setState(() {
                    currentIndex = index;
                  });
                },
                controller: pageController,
                children: _pages,
              ),

              // === 快速菜单面板 ===
              if (_isMenuVisible)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: _buildQuickMenu(),
                ),

              // === 退出提示层 ===
              if (_isExitPromptVisible)
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  child: _buildExitPrompt(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// 快速菜单面板
  Widget _buildQuickMenu() {
    return Container(
      width: _dragOffset.clamp(50, 140),
      color: mainBgColor,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 80.h),
            _buildQuickMenuItem(
              icon: Assets.images.userIcon.path,
              label: 'account_soft'.tr,
              onTap: () {
                _resetDrag();
                Get.to(UserSoftPage());
              },
            ),
            SizedBox(height: 12.h),
            _buildQuickMenuItem(
              icon: Assets.images.radarIcon5.path,
              label: 'clue_collection'.tr,
              onTap: () {
                _resetDrag();
                vm.getRandomStatus();
                Get.to(ClubAgreementPage());
              },
            ),
            SizedBox(height: 12.h),
            _buildQuickMenuItem(
              icon: Assets.images.versionIcon.path,
              label: 'check_update'.tr,
              onTap: () {
                _resetDrag();
                if (vm.hasNewVersion.value) {
                  Get.dialog(
                    BaseAlert(
                      content: 'update_tip'.tr,
                      onConfirm: () {
                        vm.updateApp();
                      },
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  /// 快速菜单项
  Widget _buildQuickMenuItem({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final isVisible = _dragOffset > 60;
    
    return Opacity(
      opacity: isVisible ? 1.0 : 0.3,
      child: GestureDetector(
        onTap: isVisible ? onTap : null,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          child: Column(
            children: [
              Image(
                image: AssetImage(icon),
                width: 28.w,
              ),
              SizedBox(height: 4.h),
              if (_dragOffset > 80)
                Text(
                  label,
                  style: GFontStyle.regular(
                    10,
                    color: textGrayColor1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// 退出提示区域
  Widget _buildExitPrompt() {
    final promptWidth = (_dragOffset - EXIT_TRIGGER).clamp(0, 60);
    final opacity = ((_dragOffset - EXIT_TRIGGER) / 60).clamp(0, 1);

    return Container(
      width: promptWidth,
      color: Colors.red.withOpacity(0.85),
      child: Center(
        child: Opacity(
          opacity: opacity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RotatedBox(
                quarterTurns: 3,
                child: Icon(
                  Icons.exit_to_app,
                  color: Colors.white,
                  size: 20.w,
                ),
              ),
              SizedBox(height: 8.h),
              RotatedBox(
                quarterTurns: 3,
                child: Text(
                  'release_exit'.tr,
                  style: GFontStyle.regular(
                    10,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 构建左侧边栏
  Widget _buildDrawer() {
    return Drawer(
      width: 165.w,
      backgroundColor: mainBgColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 175.h,
            width: 165.w,
            color: cardBgOrange,
            padding: EdgeInsets.only(
              top: WindowSize().getStatusHeight(context),
              left: 16.w,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 65.h),
                Obx(() {
                  return Text(
                    vm.userInfo.value.nickname.toString(),
                    style: GFontStyle.regular(
                      contentTitle,
                      color: textWhiteColor,
                    ),
                  );
                }),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            height: 108.h,
            width: 148.w,
            decoration: BoxDecoration(
              color: cardBgWhite,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(5.w),
                bottomRight: Radius.circular(5.w),
              ),
              boxShadow: [
                BoxShadow(
                  color: shadowColor,
                  blurRadius: 4,
                  spreadRadius: 0,
                  offset: Offset(8, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Get.to(UserSoftPage());
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image(
                          image: AssetImage(Assets.images.userIcon.path),
                          width: 24.w,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'account_soft'.tr,
                          style: GFontStyle.regular(
                            title,
                            color: textGrayColor1,
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                Container(
                  height: 1.h,
                  width: 148.w,
                  color: textGrayColorE2,
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      vm.getRandomStatus();
                      Get.to(ClubAgreementPage());
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image(
                          image: AssetImage(Assets.images.radarIcon5.path),
                          width: 22.w,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'clue_collection'.tr,
                          style: GFontStyle.regular(
                            title,
                            color: textGrayColor1,
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            height: 54.h,
            width: 148.w,
            decoration: BoxDecoration(
              color: cardBgWhite,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(5.w),
                bottomRight: Radius.circular(5.w),
              ),
              boxShadow: [
                BoxShadow(
                  color: shadowColor,
                  blurRadius: 4,
                  spreadRadius: 0,
                  offset: Offset(8, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      vm.submitTerminals();
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'upload_devices'.tr,
                          style: GFontStyle.regular(
                            title,
                            color: textGrayColor1,
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Container(
            height: 84.h,
            width: 148.w,
            decoration: BoxDecoration(
              color: cardBgWhite,
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(5.w),
                bottomRight: Radius.circular(5.w),
              ),
              boxShadow: [
                BoxShadow(
                  color: shadowColor,
                  blurRadius: 4,
                  spreadRadius: 0,
                  offset: Offset(8, 8),
                ),
              ],
            ),
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      'app_version'.tr,
                      style: GFontStyle.regular(
                        title,
                        color: textGrayColor1,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Image(
                      image: AssetImage(Assets.images.versionIcon.path),
                      width: 14.w,
                    ),
                    SizedBox(width: 6.w),
                    Obx(() {
                      return Text(
                        vm.version.value,
                        style: GFontStyle.regular(
                          contentTitle,
                          color: textGrayColor1,
                        ),
                      );
                    }),
                  ],
                ),
                SizedBox(height: 6.h),
                GestureDetector(
                  onTap: () {
                    if (vm.hasNewVersion.value) {
                      Get.dialog(
                        BaseAlert(
                          content: 'update_tip'.tr,
                          onConfirm: () {
                            vm.updateApp();
                          },
                        ),
                      );
                    }
                  },
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Obx(() {
                        return vm.hasNewVersion.value
                            ? Container(
                                height: 8.w,
                                width: 8.w,
                                margin: EdgeInsets.only(right: 6.w),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(4.w),
                                ),
                              )
                            : SizedBox();
                      }),
                      Text(
                        'check_update'.tr,
                        style: GFontStyle.both(
                          title,
                          color: textBlackColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Spacer(),
          SizedBox(height: 34.h),
        ],
      ),
    );
  }
}
