import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

const String _scriptId = 'sb-google-maps-js';
Future<bool>? _inFlight;

bool _isGoogleMapsReady() {
  if (!globalContext.has('google')) return false;
  final googleObj = globalContext['google'];
  if (googleObj == null || googleObj.isUndefinedOrNull) return false;
  if (!googleObj.isA<JSObject>()) return false;
  final mapsObj = (googleObj as JSObject)['maps'];
  return mapsObj != null && !mapsObj.isUndefinedOrNull;
}

Future<bool> ensureGoogleMapsLoaded(String apiKey) {
  if (_isGoogleMapsReady()) return Future.value(true);
  if (_inFlight != null) return _inFlight!;

  final trimmed = apiKey.trim();
  if (trimmed.isEmpty) return Future.value(false);

  final completer = Completer<bool>();
  final existing = web.document.getElementById(_scriptId);
  final web.HTMLScriptElement script;
  if (existing != null && existing.isA<web.HTMLScriptElement>()) {
    script = existing as web.HTMLScriptElement;
  } else {
    script = web.document.createElement('script') as web.HTMLScriptElement
      ..id = _scriptId
      ..async = true
      ..src =
          'https://maps.googleapis.com/maps/api/js?key=${Uri.encodeQueryComponent(trimmed)}';
    web.document.head?.appendChild(script);
  }

  void completeSafe(bool ok) {
    if (!completer.isCompleted) {
      completer.complete(ok);
    }
    if (!ok) {
      _inFlight = null;
    }
  }

  script.addEventListener(
    'load',
    ((JSAny? _) => completeSafe(_isGoogleMapsReady())).toJS,
  );
  script.addEventListener(
    'error',
    ((JSAny? _) => completeSafe(false)).toJS,
  );

  Timer(const Duration(seconds: 10), () {
    completeSafe(_isGoogleMapsReady());
  });

  _inFlight = completer.future;
  return _inFlight!;
}
