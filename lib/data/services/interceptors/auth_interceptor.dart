import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:asmrapp/data/repositories/auth_repository.dart';
import 'package:asmrapp/presentation/viewmodels/auth_viewmodel.dart';
import 'package:asmrapp/utils/logger.dart';

class AuthInterceptor extends Interceptor {
  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    try {
      final authRepository = GetIt.I<AuthRepository>();
      final authData = await authRepository.getAuthData();

      if (authData?.token != null) {
        options.headers['Authorization'] = 'Bearer ${authData!.token}';
      }

      handler.next(options);
    } catch (e) {
      AppLogger.error('AuthInterceptor: 处理请求失败', e);
      handler.next(options);  // 即使出错也继续请求
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 &&
        GetIt.I.isRegistered<AuthViewModel>()) {
      try {
        await GetIt.I<AuthViewModel>().clearInvalidSession();
      } catch (e) {
        AppLogger.error('AuthInterceptor: 清理失效登录态失败', e);
      }
    }
    handler.next(err);
  }
}
