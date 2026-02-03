import '../repositories/login_repository.dart';

class AuthService {
  final LoginRepository _loginRepository = LoginRepository();

  Future<bool> authenticate(String username, String password) async {
    if (username.isEmpty || password.isEmpty) {
      return false;
    }
    return await _loginRepository.login(username, password);
  }
}
