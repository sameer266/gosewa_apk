import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:dio/dio.dart';
import 'package:gosewabooking/config/constants/api_config.dart';
import 'package:gosewabooking/core/data/datasource/token_storage.dart';
import 'package:gosewabooking/core/network/client_info.dart';

/// Manages a single SSE connection for a schedule's seat map.
///
/// Usage:
///   final sse = SeatSSEService(scheduleId: '42');
///   sse.stream.listen((event) { ... });
///   sse.connect();
///   // later:
///   sse.dispose();
class SeatSSEService {
  final String scheduleId;

  SeatSSEService({required this.scheduleId});

  final StreamController<SeatSSEEvent> _controller =
      StreamController.broadcast();

  Stream<SeatSSEEvent> get stream => _controller.stream;

  StreamSubscription? _subscription;
  bool _disposed = false;

  /// Opens the SSE connection. Reconnects automatically on error.
  Future<void> connect() async {
    if (_disposed) return;

    try {
      final String? token = await getAccessToken();
      if (token == null) {
        developer.log('SSE: no access token', name: 'SeatSSE');
        return;
      }

      final String url =
          '${ApiConfig.baseUrl}/api/seats/sse/$scheduleId/';

      developer.log('SSE: connecting to $url', name: 'SeatSSE');

      // Use a plain Dio with infinite receive timeout for streaming
      final dio = Dio(BaseOptions(
        receiveTimeout: Duration.zero, // never timeout — it's a stream
        connectTimeout: const Duration(seconds: 12),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'text/event-stream',
          'Cache-Control': 'no-cache',
        },
        responseType: ResponseType.stream,
      ));

      final response = await dio.get(url);
      final stream = response.data.stream as Stream<List<int>>;

      String buffer = '';

      _subscription = stream.listen(
        (bytes) {
          if (_disposed) return;
          buffer += utf8.decode(bytes, allowMalformed: true);

          // SSE messages are terminated by double newline
          while (buffer.contains('\n\n')) {
            final idx = buffer.indexOf('\n\n');
            final rawMessage = buffer.substring(0, idx).trim();
            buffer = buffer.substring(idx + 2);

            if (rawMessage.isEmpty || rawMessage.startsWith(':')) {
              // heartbeat comment — ignore
              continue;
            }

            if (rawMessage.startsWith('data:')) {
              final jsonStr = rawMessage.substring(5).trim();
              try {
                final Map<String, dynamic> parsed = jsonDecode(jsonStr);
                _controller.add(SeatSSEEvent.fromJson(parsed));
              } catch (e) {
                developer.log('SSE parse error: $e', name: 'SeatSSE');
              }
            }
          }
        },
        onError: (error) {
          developer.log('SSE stream error: $error', name: 'SeatSSE');
          _scheduleReconnect();
        },
        onDone: () {
          developer.log('SSE stream closed', name: 'SeatSSE');
          _scheduleReconnect();
        },
        cancelOnError: false,
      );
    } catch (e) {
      developer.log('SSE connect error: $e', name: 'SeatSSE');
      _scheduleReconnect();
    }
  }

  void _scheduleReconnect() {
    if (_disposed) return;
    Future.delayed(const Duration(seconds: 5), () {
      if (!_disposed) {
        developer.log('SSE: reconnecting...', name: 'SeatSSE');
        connect();
      }
    });
  }

  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    _controller.close();
  }
}

/// Represents a parsed SSE event from the server.
class SeatSSEEvent {
  final String type; // 'snapshot' | 'layout_update'
  final List<dynamic>? layout; // full layout data

  const SeatSSEEvent({required this.type, this.layout});

  factory SeatSSEEvent.fromJson(Map<String, dynamic> json) {
    return SeatSSEEvent(
      type: json['type'] as String? ?? 'unknown',
      layout: json['layout'] as List<dynamic>?,
    );
  }
}
