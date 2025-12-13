// Platform-aware base URL for the backend API.
// This file uses conditional imports: on web, it will use dart:html to compute the origin.
import 'base_url_io.dart' if (dart.library.html) 'base_url_web.dart';

String getBaseUrl() => getBaseUrlImpl();
