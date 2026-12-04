import 'dart:async';
import 'package:web_socket_channel/web_socket_channel.dart';

class TestSocketSink implements WebSocketSink {
  bool closed = false;
  final _done = Completer<void>();
  final sent = <dynamic>[];
  @override
  void add(dynamic data) => sent.add(data);
  @override
  void addError(Object error, [StackTrace? stackTrace]) {}
  @override
  Future<void> addStream(Stream<dynamic> stream) async {
    await for (final item in stream) {
      add(item);
    }
  }

  @override
  Future<void> close([int? closeCode, String? closeReason]) async {
    closed = true;
    if (!_done.isCompleted) _done.complete();
  }

  @override
  Future<void> get done => _done.future;
}

class TestSocketChannel implements WebSocketChannel {
  final incoming = StreamController<dynamic>();
  final handshake = Completer<void>();
  @override
  final TestSocketSink sink = TestSocketSink();
  TestSocketChannel({bool ready = true}) {
    if (ready) handshake.complete();
  }
  @override
  Stream<dynamic> get stream => incoming.stream;
  @override
  Future<void> get ready => handshake.future;
  @override
  String? get protocol => null;
  @override
  int? get closeCode => null;
  @override
  String? get closeReason => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
