import 'package:corextra/corextra.dart';
import 'package:dio/dio.dart';
import 'package:employee_management/core/config/config.dart';
import 'package:employee_management/shared/utils/dio/dio_interceptors.dart';
import 'package:flutter/foundation.dart';

/// The one Dio client for backend calls: base URL, timeouts, [AppInterceptor]
/// (token, session, error messages) and corextra's logger and DevTools.
/// Created on first use and then reused (top-level finals are lazy in Dart).
final Dio api =
    Dio(
        BaseOptions(
          baseUrl: AppConfig.apiBaseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 15),
          // Laravel answers errors as JSON only when the client asks for JSON.
          headers: {Headers.acceptHeader: Headers.jsonContentType},
        ),
      )
      ..interceptors.addAll([
        const AppInterceptor(),
        const AppLoggerInterceptor(enabled: kDebugMode),
        if (AppConfig.isDevToolsEnabled) const CorextraDevToolsInterceptor(),
      ]);
