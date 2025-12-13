// Web base URL implementation: uses window.location.origin to build API origin
// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

String getBaseUrlImpl() {
  try {
    final origin = html.window.location.origin;
    // During development Flutter web serves from a different port than the backend.
    // To avoid requests being routed to the web server (which doesn't implement /api),
    // default to the local backend unless the origin already proxies the API.
    if (origin.contains('localhost') || origin.contains('127.0.0.1')) {
      return 'http://127.0.0.1:3000/api';
    }
    return '$origin/api';
  } catch (e) {
    return 'http://127.0.0.1:3000/api';
  }
}
