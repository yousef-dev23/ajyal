import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';

import 'app/ajyal_app.dart';
import 'app/bindings/initial_binding.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();

  // Registered before the first frame so the app starts with the saved
  // theme and language, and route middlewares can read the session.
  InitialBinding().dependencies();

  runApp(const AjyalApp());
}
