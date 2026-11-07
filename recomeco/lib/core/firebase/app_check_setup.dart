import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

/// Chaves de site do reCAPTCHA Enterprise. São públicas, próprias do app.
const String _webRecaptchaSiteKey = '6LcFExQuAAAAADlxHT8Hn2Wp8kiORzttQtEoepOk';
const String _androidRecaptchaSiteKey =
    '6LcBExQuAAAAAGH7tzPjbn-MHuBO0lxHlXqhD9BN';

/// Ativa o App Check: provedor de debug em desenvolvimento e reCAPTCHA
/// Enterprise em builds de release.
Future<void> activateAppCheck() {
  return FirebaseAppCheck.instance.activate(
    providerWeb: kDebugMode
        ? WebDebugProvider()
        : ReCaptchaEnterpriseProvider(_webRecaptchaSiteKey),
    providerAndroid: kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidReCaptchaProvider(_androidRecaptchaSiteKey),
  );
}
