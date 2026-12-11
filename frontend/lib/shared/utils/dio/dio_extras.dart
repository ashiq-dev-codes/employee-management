import 'package:corextra/corextra.dart';
import 'package:employee_management/core/config/config.dart';
import 'package:employee_management/feature/auth/presentation/cubit/auth_cubit.dart';
import 'package:employee_management/injection_container.dart';
import 'package:employee_management/shared/utils/storage/app_storage.dart';

/// What `AppInterceptor` does to the rest of the app.
abstract final class DioExtras {
  /// Signs the admin out after the server rejected their token: forgets it in
  /// memory and on the device, then [AuthCubit] shows Login with [message].
  static Future<void> endSession(String message) async {
    // Several requests can fail together; only the first one acts.
    if (isStringEmpty(AppConfig.token)) return;
    AppConfig.token = null;

    try {
      await AppStorage.removeToken;
    } catch (e) {
      debugLog('Could not delete the token: $e', level: LogLevel.warning);
    }

    if (sl.isRegistered<AuthCubit>()) sl<AuthCubit>().sessionEnded(message);
  }
}
