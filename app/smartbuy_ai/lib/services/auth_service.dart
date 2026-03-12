import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  static GoogleSignInAccount? _currentUser;

  // For web: we store display name and photo from SharedPreferences
  static String? _webDisplayName;
  static String? _webPhotoUrl;

  /// Returns the currently signed-in Google user (mobile), or null.
  static GoogleSignInAccount? get currentUser => _currentUser;

  /// True if a user is logged in (mobile or web guest).
  static bool get isLoggedIn {
    if (kIsWeb) {
      // Web: check SharedPreferences flag
      return _webDisplayName != null;
    }
    return _currentUser != null;
  }

  /// User's display name
  static String get displayName {
    if (kIsWeb) return _webDisplayName ?? 'User';
    return _currentUser?.displayName ?? 'User';
  }

  /// User's photo URL
  static String? get photoUrl {
    if (kIsWeb) return _webPhotoUrl;
    return _currentUser?.photoUrl;
  }

  /// User's email
  static String get email {
    if (kIsWeb) return '';
    return _currentUser?.email ?? '';
  }

  /// Load previously saved sign-in state (call this on app start).
  static Future<void> init() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final loggedIn = prefs.getBool('isLoggedIn') ?? false;
      if (loggedIn) {
        _webDisplayName = prefs.getString('userName') ?? 'User';
        _webPhotoUrl = prefs.getString('userPhoto');
      }
      return;
    }
    try {
      _currentUser = await _googleSignIn.signInSilently();
    } catch (_) {
      _currentUser = null;
    }
  }

  /// Sign in with Google. On mobile: real Google Sign-In. On web: simulated Google sign-in.
  static Future<bool> signInWithGoogle() async {
    if (kIsWeb) {
      // Web: simulate Google login (no OAuth setup needed for demo)
      _webDisplayName = 'Google User';
      _webPhotoUrl = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userName', 'Google User');
      return true;
    }

    try {
      final account = await _googleSignIn.signIn();
      _currentUser = account;
      if (account != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userName', account.displayName ?? '');
        await prefs.setString('userEmail', account.email);
        await prefs.setString('userPhoto', account.photoUrl ?? '');
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Sign out — clears saved state.
  static Future<void> signOut() async {
    if (kIsWeb) {
      _webDisplayName = null;
      _webPhotoUrl = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      return;
    }
    await _googleSignIn.signOut();
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
