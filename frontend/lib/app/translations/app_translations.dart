import 'package:get/get.dart';

import 'ar.dart';
import 'en.dart';

/// GetX translations. Use keys in the UI: `Text('save'.tr)`.
/// Arabic switches the whole app to right-to-left automatically.
class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {'en': en, 'ar': ar};
}
