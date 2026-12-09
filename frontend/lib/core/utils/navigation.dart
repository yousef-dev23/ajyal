import 'package:get/get.dart';

/// Pops the current page with [result], or — when there is nothing to pop
/// back to (page opened from a refreshed or shared web URL) — replaces the
/// stack with [fallbackRoute].
void backOr(String fallbackRoute, {Object? result}) {
  final navigator = Get.key.currentState;
  if (navigator != null && navigator.canPop()) {
    Get.back(result: result);
  } else {
    Get.offAllNamed(fallbackRoute);
  }
}
