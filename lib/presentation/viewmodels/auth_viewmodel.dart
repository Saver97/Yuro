import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:asmrapp/data/models/auth/auth_resp/auth_resp.dart';
import 'package:asmrapp/data/services/auth_service.dart';
import 'package:asmrapp/data/repositories/auth_repository.dart';
import 'package:asmrapp/utils/logger.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService;
  final AuthRepository _authRepository;
  AuthResp? _authData;
  bool _isLoading = false;
  String? _error;

  AuthViewModel({
    required AuthService authService,
    required AuthRepository authRepository,
  })  : _authService = authService,
        _authRepository = authRepository {
    _loadSavedAuth();
  }

  Future<void> _loadSavedAuth() async {
    _authData = await _authRepository.getAuthData();
    if (_authData != null) {
      AppLogger.info('加载保存的认证数据: ${_authData?.user?.name}');
    }
    notifyListeners();
  }

  Future<void> login(String name, String password) async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      AppLogger.info('AuthViewModel: 开始登录流程');
      _authData = await _authService.login(name, password);

      // 保存认证数据
      await _authRepository.saveAuthData(_authData!);

      AppLogger.info('''
登录成功，完整数据:
- token: ${_authData?.token}
- loggedIn: ${_authData?.user?.loggedIn}
- name: ${_authData?.user?.name}
- group: ${_authData?.user?.group}
- email: ${_authData?.user?.email}
- recommenderUuid: ${_authData?.user?.recommenderUuid}
      ''');

    } catch (e) {
      AppLogger.error('AuthViewModel: 登录失败', e);
      _error = e.toString();
      _authData = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    AppLogger.info('AuthViewModel: 执行登出');
    AppLogger.info('''
登出用户信息:
- name: ${_authData?.user?.name}
- group: ${_authData?.user?.group}
- token: ${_authData?.token}
    ''');

    await _authRepository.clearAuthData();
    _authData = null;
    notifyListeners();
  }

  Future<void> clearInvalidSession() async {
    await _authRepository.clearAuthData();
    if (_authData == null) return;
    _authData = null;
    notifyListeners();
  }

  Future<void> verifySession() async {
    final current = _authData;
    final token = current?.token;
    if (token == null || token.isEmpty) return;
    try {
      final verified = await _authService.verifySession(token);
      if (verified.user?.loggedIn == false) {
        await clearInvalidSession();
        return;
      }
      _authData = verified.copyWith(token: verified.token?.isNotEmpty == true ? verified.token : token);
      await _authRepository.saveAuthData(_authData!);
      notifyListeners();
    } on DioException catch (e) {
      // Keep the local session on network failures. A 401 is the explicit invalid-session signal.
      if (e.response?.statusCode == 401) await clearInvalidSession();
    } catch (_) {
      // Keep the local session when the network is unavailable.
    }
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  bool get isLoggedIn =>
      (_authData?.token?.isNotEmpty ?? false) && (_authData?.user?.loggedIn ?? false);
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get username => _authData?.user?.name;
  String? get token => _authData?.token;
  String? get group => _authData?.user?.group;
  bool? get isUserLoggedIn => _authData?.user?.loggedIn;
  String? get recommenderUuid => _authData?.user?.recommenderUuid;

  Future<void> loadSavedAuth() async {
    _authData = await _authRepository.getAuthData();
    if (_authData != null) {
      AppLogger.info('加载保存的认证数据: ${_authData?.user?.name}');
    }
    notifyListeners();
  }
}
