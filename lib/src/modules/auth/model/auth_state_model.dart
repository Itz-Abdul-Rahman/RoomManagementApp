import '/src/src.dart';

class AuthState {
  final bool isLoading;
  final User? user;
  final String? error;
  final bool isInitialized;

  const AuthState({
    this.isLoading = false,
    this.user,
    this.error,
    this.isInitialized = false,
  });

  AuthState copyWith({
    bool? isLoading,
    User? user,
    String? error,
    bool? isInitialized,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user,
      error: error ?? this.error,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }

  @override
  String toString() {
    return "AuthState(isLoading: $isLoading, user: $user, error: $error, isInitialized: $isInitialized)";
  }

  bool get isAuthenticated => user != null;
}
