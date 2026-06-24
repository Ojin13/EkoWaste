import 'package:ecowaste/service/dump_service.dart';
import 'package:ecowaste/service/event_service.dart';
import 'package:ecowaste/service/firebase/firebase_auth_service.dart';
import 'package:ecowaste/service/firebase/firebase_functions_service.dart';
import 'package:ecowaste/service/firebase/firebase_storage_service.dart';
import 'package:ecowaste/service/position_tracker.dart';
import 'package:ecowaste/service/report_service.dart';
import 'package:ecowaste/service/settings_controller.dart';
import 'package:ecowaste/theme/theme_provider.dart';
import 'package:get_it/get_it.dart';

import '../../service/image_data_service.dart';
import '../../service/material_info_service.dart';
import '../../service/user_service.dart';

final get = GetIt.instance;

class IocContainer {
  static void setup() {
    // Register SettingsController
    get.registerSingleton(SettingsController());

    // Register Firebase Functions
    get.registerSingleton(FirebaseFunctionsService());

    // Register User Service
    get.registerSingleton(UserService());

    // Register Firebase auth
    get.registerSingleton(FirebaseAuthService());

    // Register PositionTracker
    get.registerSingleton(PositionTracker());

    // Register a ThemeProvider
    get.registerSingleton(ThemeProvider());

    // Register Image Data Service
    get.registerSingleton(ImageDataService());

    // Register Firebase storage
    get.registerSingleton(FirebaseStorageService());

    // Register ReportService
    get.registerSingleton(ReportService());

    // Register DumpService
    get.registerSingleton(DumpService());

    // Register EventService
    get.registerSingleton(EventService());

    // Register MaterialInfoService
    get.registerSingleton(MaterialInfoService());
  }
}
