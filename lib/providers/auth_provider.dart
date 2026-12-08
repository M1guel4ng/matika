import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:matika/models/auth_models.dart';
import 'package:matika/models/math_models.dart';
import 'package:matika/services/api_client.dart';
import 'package:matika/services/auth_service.dart';

class AuthState {
  const AuthState({
    this.isLoading = false,
    this.session,
    this.errorMessage,
  });

  final bool isLoading;
  final AuthSession? session;
  final String? errorMessage;

  bool get isAuthenticated => session != null;
  AuthUser? get user => session?.usuario;

  AuthState copyWith({
    bool? isLoading,
    AuthSession? session,
    String? errorMessage,
    bool clearSession = false,
    bool clearError = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      session: clearSession ? null : (session ?? this.session),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._authService, this._appState) : super(const AuthState());

  final AuthService _authService;
  final MatikaAppState _appState;

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final AuthSession session = await _authService.login(
        email: email,
        password: password,
      );
      _appState.syncFromAuthUser(session.usuario);
      state = state.copyWith(
        isLoading: false,
        session: session,
        clearError: true,
      );
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String nivelPartida,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final AuthSession session = await _authService.register(
        name: name,
        email: email,
        password: password,
        nivelPartida: nivelPartida,
      );
      _appState.syncFromAuthUser(session.usuario);
      state = state.copyWith(
        isLoading: false,
        session: session,
        clearError: true,
      );
      return true;
    } on AuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message,
      );
      return false;
    }
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }

  void logout() {
    _authService.clearToken();
    _appState.resetSession();
    state = const AuthState();
  }
}

final Provider<ApiClient> apiClientProvider = Provider<ApiClient>((Ref ref) {
  return ApiClient();
});

final Provider<AuthService> authServiceProvider = Provider<AuthService>((Ref ref) {
  return AuthService(ref.watch(apiClientProvider));
});

final ChangeNotifierProvider<MatikaAppState> appStateProvider =
    ChangeNotifierProvider<MatikaAppState>((Ref ref) {
  return MatikaAppState();
});

final StateNotifierProvider<AuthNotifier, AuthState> authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((Ref ref) {
  return AuthNotifier(
    ref.watch(authServiceProvider),
    ref.read(appStateProvider),
  );
});
