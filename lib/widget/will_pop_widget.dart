import 'package:taxicity/widget/core_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class WillPopWidget extends StatelessWidget {
  final Widget child;
  final Widget? page;
  final bool hasRoute;

  const WillPopWidget({
    super.key,
    required this.child,
    this.hasRoute = true,
    this.page,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: page == null ? true : false,
      onPopInvokedWithResult: (pop, res) async {
        if (!hasRoute) {
          SystemNavigator.pop();
        } else {
          if (page == null) {
            CoreUtils.navigateBack(context: context);
          } else {
            CoreUtils.pushReplace(context, page!);
          }
        }
      },
      child: child,
    );
  }
}
