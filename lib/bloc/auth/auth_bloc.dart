import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/api/api_service.dart';
import '../../core/constants/app_constants.dart';
import 'auth_event.dart';
import 'auth_state.dart';

// Handles all authentication logic - OTP flow, login, logout
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final ApiService apiService;
  
  // Store temporary auth data during OTP flow
  String? _currentPhone;
  String? _currentOtp;
  bool? _userExists;
  String? _currentNickname;
  String? _currentToken;

  AuthBloc({required this.apiService}) : super(AuthInitial()) {
    on<AuthSendOtp>(_onSendOtp);
    on<AuthVerifyOtp>(_onVerifyOtp);
    on<AuthCreateAccount>(_onCreateAccount);
    on<AuthLogout>(_onLogout);
    on<AuthCheckStatus>(_onCheckStatus);
  }

  Future<void> _onSendOtp(
      AuthSendOtp event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      _currentPhone = event.phone;
      final response = await apiService.sendOtp(event.phone);
      
      if (response['status'] == 'success') {
        // Store OTP and user info for verification step
        _currentOtp = response['otp'] as String;
        _userExists = response['user_exists'] as bool;
        _currentNickname = response['nickname'] as String?;
        _currentToken = response['token'] as String?;

        emit(AuthOtpSent(
          phone: event.phone,
          otp: _currentOtp!,
          userExists: _userExists!,
          nickname: _currentNickname,
        ));
      } else {
        emit(AuthError(response['message'] ?? 'Failed to send OTP'));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onVerifyOtp(
      AuthVerifyOtp event, Emitter<AuthState> emit) async {
    // Validate OTP was sent first
    if (_currentOtp == null || _currentPhone == null) {
      emit(const AuthError('Please send OTP first'));
      return;
    }

    // Check if OTP matches
    if (event.otp != _currentOtp) {
      emit(const AuthError('Invalid OTP'));
      return;
    }

    emit(AuthLoading());

    try {
      if (_userExists == true && _currentNickname != null && _currentToken != null) {
        // Existing user - already has token from sendOtp response
        final token = _currentToken!;
        
        // Save auth data to persist login
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyToken, token);
        await prefs.setString(AppConstants.keyNickname, _currentNickname!);
        await prefs.setString(AppConstants.keyPhone, _currentPhone!);
        
        apiService.setToken(token);

        emit(AuthAuthenticated(
          token: token,
          nickname: _currentNickname!,
        ));
      } else {
        // New user - need to collect nickname first
        emit(AuthOtpVerified(
          token: '', // Will get token after creating account
          nickname: '',
        ));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onCreateAccount(
      AuthCreateAccount event, Emitter<AuthState> emit) async {
    // Try to get phone from memory, fallback to SharedPreferences
    if (_currentPhone == null || _currentPhone!.isEmpty) {
      final prefs = await SharedPreferences.getInstance();
      final savedPhone = prefs.getString(AppConstants.keyPhone);
      if (savedPhone != null && savedPhone.isNotEmpty) {
        _currentPhone = savedPhone;
      } else {
        emit(const AuthError('Phone number not found. Please start over.'));
        return;
      }
    }

    emit(AuthLoading());

    try {
      if (_currentPhone == null || _currentPhone!.isEmpty) {
        emit(const AuthError('Phone number is required'));
        return;
      }

      final response = await apiService.createAccount(
        _currentPhone!,
        event.nickname,
      );

      if (response['status'] == 'success') {
        final token = response['token'] as String?;
        if (token == null || token.isEmpty) {
          emit(const AuthError('Failed to get authentication token'));
          return;
        }
        
        // Save auth data for future sessions
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.keyToken, token);
        await prefs.setString(AppConstants.keyNickname, event.nickname);
        if (_currentPhone != null) {
          await prefs.setString(AppConstants.keyPhone, _currentPhone!);
        }
        
        apiService.setToken(token);

        emit(AuthAuthenticated(
          token: token,
          nickname: event.nickname,
        ));
      } else {
        emit(AuthError(response['message'] ?? 'Failed to create account'));
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onLogout(AuthLogout event, Emitter<AuthState> emit) async {
    // Clear all saved auth data
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyToken);
    await prefs.remove(AppConstants.keyNickname);
    await prefs.remove(AppConstants.keyPhone);
    apiService.setToken('');
    emit(AuthUnauthenticated());
  }

  // Check if user is already logged in (on app startup)
  Future<void> _onCheckStatus(
      AuthCheckStatus event, Emitter<AuthState> emit) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.keyToken);
    final nickname = prefs.getString(AppConstants.keyNickname);

    if (token != null && nickname != null) {
      // User is logged in, restore session
      apiService.setToken(token);
      emit(AuthAuthenticated(token: token, nickname: nickname));
    } else {
      emit(AuthUnauthenticated());
    }
  }
}

