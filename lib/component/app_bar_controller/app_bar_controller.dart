import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

mixin AppBarControllerMixin<T extends StatefulWidget>
on State<T>, TickerProvider {

  bool showAppBar = true;
  late AnimationController animationController;
  late Animation<Offset> offsetAnimation;

  void initAppBarController() {
    animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    offsetAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -1),
    ).animate(CurvedAnimation(
      parent: animationController,
      curve: Curves.easeInOut,
    ));
  }

  void toggleAppBar() {
    setState(() => showAppBar = !showAppBar);

    if (showAppBar) {
      animationController.reverse();
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    } else {
      animationController.forward();
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
  }

  @override
  void dispose() {
    animationController.dispose();
    super.dispose();
  }
}
