import 'package:supabase_flutter/supabase_flutter.dart';

/// Everything about accounts: sign up, sign in, sign out.
/// Uses Supabase Auth (email + password).
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._(); // one shared object

  final SupabaseClient _db = Supabase.instance.client;

  /// Is somebody signed in right now? (the session is remembered on the device)
  bool get isSignedIn => _db.auth.currentSession != null;

  String? get userId => _db.auth.currentUser?.id;

  /// Creates a new account.
  /// The database trigger "handle_new_user" then creates the profile row
  /// and a welcome notification automatically.
  /// Returns null on success, or an error message to show.
  Future<String?> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    try {
      final response = await _db.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'full_name': fullName.trim()}, // read by the trigger
      );
      if (response.session == null) {
        return 'Please confirm your email, then sign in.';
      }
      return null;
    } on AuthRetryableFetchException {
      return 'No internet connection. Please try again.';
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'No internet connection. Please try again.';
    }
  }

  /// Signs in with email & password. Returns null on success, or an error message.
  Future<String?> signIn(
      {required String email, required String password}) async {
    try {
      await _db.auth
          .signInWithPassword(email: email.trim(), password: password);
      return null;
    } on AuthRetryableFetchException {
      return 'No internet connection. Please try again.';
    } on AuthException catch (e) {
      return e.message == 'Invalid login credentials'
          ? 'Wrong email or password.'
          : e.message;
    } catch (_) {
      return 'No internet connection. Please try again.';
    }
  }

  Future<void> signOut() => _db.auth.signOut();

  /// Forgets the session on this device only (no network call needed).
  Future<void> signOutLocally() async {
    try {
      await _db.auth.signOut(scope: SignOutScope.local);
    } catch (_) {
      // The session is already invalid on the server – nothing else to do.
    }
  }

  /// True when [error] means "your saved session is no longer valid"
  /// (expired / revoked token), and false for network problems.
  static bool isSessionError(Object error) {
    if (error is AuthRetryableFetchException) return false; // network problem
    if (error is AuthException) return true; // e.g. invalid refresh token
    if (error is PostgrestException) {
      // PGRST301 / PGRST303 = JWT invalid or expired
      return error.code == 'PGRST301' ||
          error.code == 'PGRST303' ||
          error.message.contains('JWT');
    }
    return false;
  }
}
