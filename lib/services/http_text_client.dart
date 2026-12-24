export 'http_text_client_stub.dart'
    if (dart.library.io) 'http_text_client_io.dart'
    if (dart.library.js_interop) 'http_text_client_web.dart';
