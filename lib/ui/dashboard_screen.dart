import 'package:taxicity/constant/constant.dart';
import 'package:taxicity/controller/dash_board_controller.dart';
import 'package:taxicity/ui/main_screen/screens/main_screen.dart';
import 'package:taxicity/utils/utils.dart';
import 'package:taxicity/widget/will_pop_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

class DashBoardScreen extends StatelessWidget {
  const DashBoardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<DashBoardController>(
      init: DashBoardController(),
      builder: (controller) {
        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title:
                controller.selectedDrawerIndex.value != 0 &&
                    controller.selectedDrawerIndex.value != 6
                ? Text(
                    controller
                        .drawerItems[controller.selectedDrawerIndex.value]
                        .title,
                    style: const TextStyle(color: Colors.white),
                  )
                : const Text(""),
            leading: Builder(
              builder: (context) {
                return InkWell(
                  onTap: () {
                    Scaffold.of(context).openDrawer();
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: 10,
                      right: 10,
                      top: 20,
                      bottom: 20,
                    ),
                    child: SvgPicture.asset('assets/icons/ic_humber.svg'),
                  ),
                );
              },
            ),
          ),
          drawer: Utils().buildAppDrawer(context, controller),
          body: WillPopWidget(
            child: controller.isLoading.value == true
                ? Constant.loader()
                : MainScreen(),
          ),
        );
      },
    );
  }
}
