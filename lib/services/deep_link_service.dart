import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../blocs/auth/auth_cubit.dart';
import '../blocs/auth/auth_state.dart';
import '../store/screens/product_link_screen.dart';

/// Opens `narxoz://store/product/{id}` links.
///
/// - app closed (cold start) or in the background: the OS starts / resumes
///   the app and `app_links` delivers the link;
/// - not logged in yet: the link is remembered and opened after login.
class DeepLinkService {
  final GlobalKey<NavigatorState> navigatorKey;
  final AuthCubit authCubit;
  final AppLinks _appLinks = AppLinks();

  int? _pendingProductId;
  String? _lastLink;
  DateTime? _lastLinkTime;

  DeepLinkService({required this.navigatorKey, required this.authCubit});

  void start() {
    if (kIsWeb) return; // the web app uses normal http:// URLs

    // Link that launched the app + links that arrive while it runs.
    _appLinks.getInitialLink().then((uri) {
      if (uri != null) handle(uri);
    }).catchError((Object _) {});
    _appLinks.uriLinkStream.listen(handle, onError: (Object _) {});

    // Open a remembered link right after a successful login.
    authCubit.stream.listen((state) {
      final id = _pendingProductId;
      if (state is AuthSuccess && id != null) {
        _pendingProductId = null;
        // let the login screen finish its own navigation first
        Future<void>.delayed(
          const Duration(milliseconds: 500),
          () => _openProduct(id),
        );
      }
    });
  }

  /// narxoz://store/product/5 -> 5, anything else -> null
  static int? parseProductId(Uri uri) {
    if (uri.scheme != 'narxoz' || uri.host != 'store') return null;
    final segments = uri.pathSegments;
    if (segments.length != 2 || segments[0] != 'product') return null;
    return int.tryParse(segments[1]);
  }

  void handle(Uri uri) {
    // The same link can arrive twice (initial link + stream): ignore repeats.
    final now = DateTime.now();
    final text = uri.toString();
    if (text == _lastLink &&
        _lastLinkTime != null &&
        now.difference(_lastLinkTime!) < const Duration(seconds: 2)) {
      return;
    }
    _lastLink = text;
    _lastLinkTime = now;

    final id = parseProductId(uri);
    if (id == null) return;

    if (authCubit.state is AuthSuccess) {
      _openProduct(id);
    } else {
      _pendingProductId = id; // opened after login
    }
  }

  void _openProduct(int id, {int attempt = 0}) {
    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      // The app is still starting: try again a bit later.
      if (attempt < 30) {
        Future<void>.delayed(
          const Duration(milliseconds: 100),
          () => _openProduct(id, attempt: attempt + 1),
        );
      }
      return;
    }
    navigator.push(
      MaterialPageRoute(builder: (_) => ProductLinkScreen(productId: id)),
    );
  }
}
