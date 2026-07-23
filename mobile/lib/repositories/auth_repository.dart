import '../models/auth_request.dart';
import '../models/auth_response.dart';
import '../models/register_request.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AuthRepository {
  AuthRepository(this._authService);

  final AuthService _authService;

  Future<AuthResponse> login(AuthRequest request) {
    return _authService.login(request);
  }

  Future<AuthResponse> register(RegisterRequest request) {
    return _authService.register(request);
  }

  Future<String?> getStoredToken() {
    return _authService.getToken();
  }

  Future<UserModel> me() {
    return _authService.me();
  }

  Future<UserModel> updateMe(UserModel user) {
    return _authService.updateMe(user);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    return _authService.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  Future<void> logout() {
    return _authService.clearToken();
  }
}
