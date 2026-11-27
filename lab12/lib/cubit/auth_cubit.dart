import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());

  static const _validEmail = 'student@narxoz.kz';
  static const _validPassword = '123456';

  Future<void> login(String email, String password) async {
    final mail = email.trim();

    if (mail.isEmpty || password.isEmpty) {
      emit(const AuthError('Please enter email and password'));
      return;
    }

    emit(const AuthLoading());

    await Future.delayed(const Duration(seconds: 2));

    if (mail == _validEmail && password == _validPassword) {
      emit(AuthSuccess(username: mail.split('@').first, email: mail));
    } else {
      emit(const AuthError('Invalid email or password'));
    }
  }

  void logout() => emit(const AuthInitial());
}
