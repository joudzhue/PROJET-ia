import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/auth_request.dart';
import '../models/register_request.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';
import '../services/auth_service.dart';

final Provider<AuthService> authServiceProvider = Provider<AuthService>(
  (Ref ref) => AuthService(),
);

final Provider<AuthRepository> authRepositoryProvider =
    Provider<AuthRepository>(
  (Ref ref) {
    return AuthRepository(ref.watch(authServiceProvider));
  },
);

final StateNotifierProvider<AuthProvider, AuthState> authProvider =
    StateNotifierProvider<AuthProvider, AuthState>(
  (Ref ref) {
    return AuthProvider(ref.watch(authRepositoryProvider));
  },
);

class AuthState {
  const AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.token,
    this.user,
    this.errorMessage,
  });

  final bool isLoading;
  final bool isAuthenticated;
  final String? token;
  final UserModel? user;
  final String? errorMessage;

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    String? token,
    UserModel? user,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      token: token ?? this.token,
      user: user ?? this.user,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class AuthProvider extends StateNotifier<AuthState> {
  AuthProvider(this._authRepository) : super(const AuthState());

  final AuthRepository _authRepository;

  Future<void> checkSession() async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final String? token = await _authRepository.getStoredToken();
      if (token == null || token.isEmpty) {
        state = const AuthState();
        return;
      }

      final UserModel user = await _authRepository.me();
      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        token: token,
        user: user,
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 401 ||
          error.response?.statusCode == 403) {
        await _authRepository.logout();
      }
      state = const AuthState();
    } on Object catch (_) {
      state = const AuthState();
    }
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final String token = (await _authRepository.login(
        AuthRequest(email: email.trim(), password: password),
      ))
          .token;

      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        token: token,
        user: UserModel(email: email.trim()),
      );
      return true;
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
      return false;
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Une erreur est survenue.',
      );
      return false;
    }
  }

  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final String token = (await _authRepository.register(
        RegisterRequest(
          firstName: firstName.trim(),
          lastName: lastName.trim(),
          email: email.trim(),
          password: password,
        ),
      ))
          .token;

      state = state.copyWith(
        isLoading: false,
        isAuthenticated: true,
        token: token,
        user: UserModel(
          email: email.trim(),
          firstName: firstName.trim(),
          lastName: lastName.trim(),
        ),
      );
      return true;
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
      return false;
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Une erreur est survenue.',
      );
      return false;
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    state = const AuthState();
  }

  Future<bool> updateProfile(UserModel user) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      final UserModel updatedUser = await _authRepository.updateMe(user);
      state = state.copyWith(isLoading: false, user: updatedUser);
      return true;
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
      return false;
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Une erreur est survenue.',
      );
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);

    try {
      await _authRepository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      state = state.copyWith(isLoading: false);
      return true;
    } on DioException catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: _messageFromDio(error),
      );
      return false;
    } on Object catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Une erreur est survenue.',
      );
      return false;
    }
  }

  String _messageFromDio(DioException error) {
    final int? statusCode = error.response?.statusCode;

    if (statusCode == 401 || statusCode == 403) {
      return 'Email ou mot de passe incorrect.';
    }

    if (statusCode == 409 || statusCode == 400) {
      return 'Les informations envoyees sont invalides.';
    }

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.connectionError) {
      return 'Impossible de joindre le serveur.';
    }

    return 'Une erreur est survenue.';
  }
}
