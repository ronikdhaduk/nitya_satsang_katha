import 'package:animated_search/animated_search.dart';
import 'package:sizer/sizer.dart';

import '../utils/app_color_const.dart';

class SubmitBtn extends StatelessWidget {
  final VoidCallback onPress;
  final String btnName;
  final Color? foregroundColor;
  final Color? backgroundColor;
  final bool isLoading;

  const SubmitBtn({
    super.key,
    this.isLoading = false,
    this.backgroundColor = AppColorConst.primaryColor,
    this.foregroundColor = AppColorConst.splashTextColor,
    required this.onPress,
    required this.btnName,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor ?? AppColorConst.primaryColor,
        foregroundColor: foregroundColor ?? AppColorConst.splashTextColor,
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 8
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      onPressed: isLoading ? null : onPress,
      child: isLoading
          ? const SizedBox(
              key: ValueKey("loader"),
              height: 30,
              width: 30,
              child: CircularProgressIndicator(
                color: Colors.white,
              ),
            )
          : Text(
              btnName,
              key: const ValueKey("text"),
              style: TextStyle(
                fontSize: 20.px,
                fontWeight: FontWeight.bold,
                fontFamily: "Poppins",
              ),
            ),
    );
  }
}
