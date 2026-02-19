import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import '../errors/exceptions.dart';

class BiometricHelper {
  final LocalAuthentication _localAuth;

  BiometricHelper(this._localAuth);

  // Check if biometric is available
  Future<bool> isBiometricAvailable() async {
    try {
      final bool canAuthenticateWithBiometrics = await _localAuth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await _localAuth.isDeviceSupported();
      return canAuthenticate;
    } catch (e) {
      throw BiometricException('Failed to check biometric availability: $e');
    }
  }

  // Get available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      return await _localAuth.getAvailableBiometrics();
    } catch (e) {
      throw BiometricException('Failed to get available biometrics: $e');
    }
  }

  // Authenticate with biometrics
  Future<bool> authenticate({required String reason, bool useErrorDialogs = true, bool stickyAuth = true}) async {
    try {
      final bool isAvailable = await isBiometricAvailable();

      if (!isAvailable) {
        throw BiometricException('Biometric authentication not available');
      }

      print('Starting biometric authentication...');

      return await _localAuth.authenticate(
        localizedReason: reason,
        authMessages: const <AuthMessages>[
          AndroidAuthMessages(
            signInTitle: 'Biometric Authentication',
            cancelButton: 'Cancel',
            biometricHint: 'Verify your identity',
          ),
        ],
        options: AuthenticationOptions(useErrorDialogs: useErrorDialogs, stickyAuth: stickyAuth, biometricOnly: false),
      );
    } catch (e) {
      print('Biometric authentication error: $e');
      throw BiometricException('Authentication failed: $e');
    }
  }

  // Stop authentication
  Future<void> stopAuthentication() async {
    try {
      await _localAuth.stopAuthentication();
    } catch (e) {
      throw BiometricException('Failed to stop authentication: $e');
    }
  }
}
