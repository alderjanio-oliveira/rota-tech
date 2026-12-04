import 'dart:convert';
import 'package:app_tracking/core/services/traccar_socket_service.dart';
import 'package:app_tracking/core/services/user_session_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'socket_fixtures.dart';
import 'support.dart';

void main() {
  setUpAll(initializeTestApp);
  testWidgets('A malformed frame or failing consumer cannot break the other consumers', (tester) async {
    final session = UserSessionService()..setSessionId('test-session');
    final channel = TestSocketChannel();
    final socket = TraccarWebSocketService(session: session, factory: (_, _) => channel);
    var received = 0;
    var failures = 0;
    void bad(Map<String, dynamic> data) => throw StateError('consumer');
    void good(Map<String, dynamic> data) {
      received++;
    }

    socket.connect(
      onData: bad,
      onError: (_) {
        failures++;
      },
    );
    socket.connect(onData: good);
    await tester.pump();
    expect(socket.connected.value, isTrue);
    channel.incoming.add('not JSON');
    channel.incoming.add(jsonEncode({'positions': []}));
    channel.incoming.add(jsonEncode({'devices': []}));
    await tester.pump();
    expect(received, 2);
    expect(failures, 2);
    expect(socket.connected.value, isTrue);
    socket.removeListener(bad);
    expect(channel.sink.closed, isFalse);
    socket.removeListener(good);
    await tester.pump();
    expect(channel.sink.closed, isTrue);
  });
  testWidgets('A disconnect reconnects once and shutdown cancels further reconnects', (tester) async {
    final session = UserSessionService()..setSessionId('test-session');
    final channels = <TestSocketChannel>[];
    final socket = TraccarWebSocketService(
      session: session,
      reconnectDelay: const Duration(milliseconds: 5),
      factory: (_, _) {
        final channel = TestSocketChannel();
        channels.add(channel);
        return channel;
      },
    );
    var received = 0;
    socket.connect(
      onData: (_) {
        received++;
      },
    );
    await tester.pump();
    channels.first.incoming.addError(StateError('network'));
    await tester.pump();
    expect(socket.connected.value, isFalse);
    await tester.pump(const Duration(milliseconds: 5));
    await tester.pump();
    expect(channels.length, 2);
    expect(socket.connected.value, isTrue);
    channels.last.incoming.add('{}');
    await tester.pump();
    expect(received, 1);
    channels.last.incoming.addError(StateError('network'));
    await tester.pump();
    socket.disconnect();
    await tester.pump(const Duration(seconds: 10));
    expect(channels.length, 2);
    expect(socket.connected.value, isFalse);
  });
  testWidgets('A late handshake from the old connection cannot replace the resumed connection', (tester) async {
    final session = UserSessionService()..setSessionId('test-session');
    final old = TestSocketChannel(ready: false);
    final next = TestSocketChannel();
    var calls = 0;
    final socket = TraccarWebSocketService(session: session, factory: (_, _) => calls++ == 0 ? old : next);
    socket.connect(onData: (_) {});
    expect(socket.connected.value, isFalse);
    socket.reconnect();
    await tester.pump();
    expect(socket.connected.value, isTrue);
    old.handshake.completeError(StateError('late handshake'));
    await tester.pump();
    expect(socket.connected.value, isTrue);
    expect(calls, 2);
    socket.disconnect();
    await tester.pump();
  });
}
