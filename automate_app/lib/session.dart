import 'package:shared_preferences/shared_preferences.dart';

/// Persists the login session. There is intentionally NO auto-logout:
/// the user stays signed in until they tap Logout themselves.
class Session {
  static const _kLoggedIn = 'logged_in';
  static const _kUserId = 'user_id';
  static const _kEmail = 'email';
  static const _kRemember = 'remember_me';
  static const _kAutoTrade = 'auto_trading';

  static late SharedPreferences _p;

  static Future<void> init() async {
    _p = await SharedPreferences.getInstance();
  }

  static bool get isLoggedIn => _p.getBool(_kLoggedIn) ?? false;
  static String get userId => _p.getString(_kUserId) ?? '';
  static String get email => _p.getString(_kEmail) ?? '';
  static bool get rememberMe => _p.getBool(_kRemember) ?? true;
  static bool get autoTrading => _p.getBool(_kAutoTrade) ?? true;

  /// Last used credentials to prefill the login form.
  static String get savedUserId => rememberMe ? userId : '';
  static String get savedEmail => rememberMe ? email : '';

  static Future<void> login({
    required String userId,
    required String email,
    required bool remember,
  }) async {
    await _p.setBool(_kLoggedIn, true);
    await _p.setString(_kUserId, userId);
    await _p.setString(_kEmail, email);
    await _p.setBool(_kRemember, remember);
  }

  static Future<void> setAutoTrading(bool v) => _p.setBool(_kAutoTrade, v);

  /// Manual logout only. Keeps userId/email if "Remember me" was ticked.
  static Future<void> logout() async {
    await _p.setBool(_kLoggedIn, false);
    if (!rememberMe) {
      await _p.remove(_kUserId);
      await _p.remove(_kEmail);
    }
  }
}
