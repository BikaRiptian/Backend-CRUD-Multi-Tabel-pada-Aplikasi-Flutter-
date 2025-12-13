// IO (mobile/desktop) base URL implementation
import 'dart:io' show Platform;

String getBaseUrlImpl() {
  // Android emulator maps localhost to 10.0.2.2
  if (Platform.isAndroid) return 'http://10.0.2.2:3000/api';
  // iOS simulator, desktop and other targets use localhost
  return 'http://127.0.0.1:3000/api';
}
