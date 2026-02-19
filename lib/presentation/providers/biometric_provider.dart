import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/biometric_helper.dart';

class BiometricProvider extends ChangeNotifier {
  final BiometricHelper biometricHelper;
  final FlutterSecureStorage secureStorage;

  BiometricProvider({required this.biometricHelper, required this.secureStorage});

  bool _isAvailable = false;
  bool _isEnabled = false;
  bool _isAuthenticated = false;
  List<BiometricType> _availableBiometrics = [];
  String _errorMessage = '';

  bool get isAvailable => _isAvailable;
  bool get isEnabled => _isEnabled;
  bool get isAuthenticated => _isAuthenticated;
  List<BiometricType> get availableBiometrics => _availableBiometrics;
  String get errorMessage => _errorMessage;

  // Initialize biometric
  Future<void> initialize() async {
    try {
      _isAvailable = await biometricHelper.isBiometricAvailable();

      if (_isAvailable) {
        _availableBiometrics = await biometricHelper.getAvailableBiometrics();
      }

      // Load biometric enabled state
      final enabled = await secureStorage.read(key: AppConstants.biometricEnabled);

      if (enabled == null) {
        _isEnabled = false;
        await secureStorage.write(key: AppConstants.biometricEnabled, value: 'false');
      } else {
        _isEnabled = enabled == 'true';
      }

      print(
        'Biometric Initialization: isAvailable=$_isAvailable, isEnabled=$_isEnabled, availableBiometrics=$_availableBiometrics',
      );

      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to initialize biometric: $e';
      _isAvailable = false;
      notifyListeners();
    }
  }

  // Authenticate
  Future<bool> authenticate({String? reason}) async {
    try {
      if (!_isAvailable) {
        _errorMessage = 'Biometric authentication not available';
        return false;
      }

      final authenticated = await biometricHelper.authenticate(reason: reason ?? 'Authenticate to access SecureVault');

      _isAuthenticated = authenticated;
      notifyListeners();

      return authenticated;
    } catch (e) {
      _errorMessage = 'Authentication failed: $e';
      _isAuthenticated = false;
      notifyListeners();
      return false;
    }
  }

  // Enable biometric
  Future<void> enableBiometric() async {
    await secureStorage.write(key: AppConstants.biometricEnabled, value: 'true');
    _isEnabled = true;
    notifyListeners();
  }

  // Disable biometric
  Future<void> disableBiometric() async {
    await secureStorage.write(key: AppConstants.biometricEnabled, value: 'false');
    _isEnabled = false;
    notifyListeners();
  }

  // Reset authentication state
  void resetAuthentication() {
    _isAuthenticated = false;
    notifyListeners();
  }

  // Get biometric type string
  String getBiometricTypeString() {
    if (_availableBiometrics.contains(BiometricType.face)) {
      return 'Face ID';
    } else if (_availableBiometrics.contains(BiometricType.fingerprint)) {
      return 'Fingerprint';
    } else if (_availableBiometrics.contains(BiometricType.strong) ||
        _availableBiometrics.contains(BiometricType.weak)) {
      return 'Biometric';
    }
    return 'Biometric';
  }
}
