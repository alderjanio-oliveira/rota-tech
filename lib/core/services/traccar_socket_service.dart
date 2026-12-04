import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

typedef SocketFactory = WebSocketChannel Function(Uri uri, Map<String, dynamic> headers);

class TraccarWebSocketService {
  final UserSessionService session;
  final SocketFactory _factory;
  final Duration reconnectDelay;
  final connected = false.obs;
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _reconnectTimer;
  final Map<void Function(Map<String, dynamic>), void Function(dynamic)?> _listeners = {};
  bool get isConnected => connected.value;

  TraccarWebSocketService({UserSessionService? session, SocketFactory? factory, this.reconnectDelay = const Duration(seconds: 3)})
    : session = session ?? Get.find<UserSessionService>(),
      _factory =
          factory ??
          ((uri, headers) => IOWebSocketChannel.connect(
            uri,
            headers: headers,
            pingInterval: const Duration(seconds: 30),
            connectTimeout: const Duration(seconds: 15),
          ));

  void connect({required void Function(Map<String, dynamic>) onData, void Function(dynamic)? onError}) {
    _listeners[onData] = onError;
    if (_channel == null && _reconnectTimer == null) _open();
  }

  void _open() {
    if (_listeners.isEmpty || _channel != null) return;
    if (session.sessionId.value.isEmpty) {
      _scheduleReconnect();
      return;
    }
    try {
      final uri = Uri.parse(dotenv.env['SOCKET_URL']!);
      final target = uri.hasPort ? uri : uri.replace(port: uri.scheme == 'wss' ? 443 : 80);
      final channel = _factory(target, {HttpHeaders.cookieHeader: 'JSESSIONID=${session.sessionId.value}'});
      _channel = channel;
      _subscription = channel.stream.listen(
        (message) {
          if (!identical(_channel, channel)) return;
          Map<String, dynamic> data;
          try {
            final decoded = jsonDecode(message is String ? message : utf8.decode(message as List<int>));
            if (decoded is! Map<String, dynamic>) return;
            data = decoded;
          } catch (_) {
            return;
          } // Invalid frames cannot stop subsequent valid telemetry.
          for (final listener in List.of(_listeners.keys)) {
            if (!_listeners.containsKey(listener)) continue;
            try {
              listener(data);
            } catch (error) {
              _report(error, listener: listener);
            }
          }
        },
        onError: (Object error) {
          if (identical(_channel, channel)) {
            _report(error);
            _drop();
          }
        },
        onDone: () {
          if (identical(_channel, channel)) _drop();
        },
      );
      channel.ready
          .then((_) {
            if (identical(_channel, channel)) connected.value = true;
          })
          .catchError((Object error) {
            if (identical(_channel, channel)) {
              _report(error);
              _drop();
            }
          });
    } catch (error) {
      _report(error);
      _drop();
    }
  }

  void _report(Object error, {void Function(Map<String, dynamic>)? listener}) {
    if (kDebugMode) debugPrint('[traccar-socket] ${error.runtimeType}');
    final callbacks = listener == null ? _listeners.values.toList() : [_listeners[listener]];
    for (final callback in callbacks) {
      try {
        callback?.call(error);
      } catch (_) {
        /* consumer errors are isolated */
      }
    }
  }

  void _closeChannel() {
    final subscription = _subscription;
    final channel = _channel;
    _subscription = null;
    _channel = null;
    connected.value = false;
    if (subscription != null) unawaited(subscription.cancel().catchError((Object _) {}));
    if (channel != null) unawaited(channel.sink.close().catchError((Object _) {}));
  }

  void _drop() {
    _closeChannel();
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_listeners.isEmpty || _reconnectTimer != null) return;
    _reconnectTimer = Timer(reconnectDelay, () {
      _reconnectTimer = null;
      _open();
    });
  }

  void reconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _closeChannel();
    if (_listeners.isNotEmpty) _open();
  }

  void removeListener(void Function(Map<String, dynamic>) onData) {
    _listeners.remove(onData);
    if (_listeners.isEmpty) disconnect();
  }

  void disconnect() {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _listeners.clear();
    _closeChannel();
  }
}
