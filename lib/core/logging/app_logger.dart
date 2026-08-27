import 'dart:convert';
import 'package:flutter/foundation.dart';

class AppLogger {
  AppLogger._();

  static const _reset = '\x1B[0m';
  static const _bold = '\x1B[1m';
  static const _dim = '\x1B[2m';
  static const _cyan = '\x1B[36m';
  static const _green = '\x1B[32m';
  static const _yellow = '\x1B[33m';
  static const _magenta = '\x1B[35m';
  static const _red = '\x1B[31m';
  static const _white = '\x1B[37m';
  static const _gold = '\x1B[33m';

  static String _time() {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}.'
        '${now.millisecond.toString().padLeft(3, '0')}';
  }

  static void _print(String line) {
    if (!kDebugMode) return;
    // ignore: avoid_print
    print(line);
  }

  static const _sensitiveKeys = {
    'authorization',
    'password',
    'otp',
    'accesstoken',
    'refreshtoken',
    'token',
    'phone',
    'mobile',
    'pannumber',
    'gstnumber',
  };

  static dynamic _redact(dynamic data) {
    if (data is Map) {
      return data.map((key, value) {
        final normalizedKey = key.toString().toLowerCase().replaceAll(
          RegExp(r'[^a-z]'),
          '',
        );
        return MapEntry(
          key,
          _sensitiveKeys.contains(normalizedKey)
              ? '[REDACTED]'
              : _redact(value),
        );
      });
    }
    if (data is List) return data.map(_redact).toList();
    return data;
  }

  static String _prettyJson(dynamic data) {
    try {
      final decoded = data is String ? jsonDecode(data) : data;
      return const JsonEncoder.withIndent('  ').convert(_redact(decoded));
    } catch (_) {
      return data.toString();
    }
  }

  static void apiRequest(
    String method,
    String url, {
    dynamic body,
    Map<String, String>? headers,
  }) {
    final buffer = StringBuffer();
    buffer.writeln(
      '$_cyan┌──────────────────────────────────────────────────────────$_reset',
    );
    buffer.writeln(
      '$_cyan│$_reset $_bold🌐 API REQUEST$_reset  $_dim[${_time()}]$_reset',
    );
    buffer.writeln('$_cyan│$_reset $_bold$method$_reset  $url');
    if (headers != null && headers.isNotEmpty) {
      final safe = Map<String, String>.from(headers);
      if (safe.containsKey('Authorization')) {
        safe['Authorization'] = '[REDACTED]';
      }
      buffer.writeln('$_cyan│$_reset $_dim Headers: $safe$_reset');
    }
    if (body != null && (body is! Map || body.isNotEmpty)) {
      buffer.writeln('$_cyan│$_reset $_dim Body:$_reset');
      for (final line in _prettyJson(body).split('\n')) {
        buffer.writeln('$_cyan│$_reset   $line');
      }
    }
    buffer.write(
      '$_cyan└──────────────────────────────────────────────────────────$_reset',
    );
    _print(buffer.toString());
  }

  static void apiResponse(
    int statusCode,
    String url, {
    dynamic body,
    Duration? duration,
  }) {
    final color = statusCode >= 200 && statusCode < 300 ? _green : _yellow;
    final icon = statusCode >= 200 && statusCode < 300 ? '✅' : '⚠️';
    final buffer = StringBuffer();
    buffer.writeln(
      '$color▶ $icon API RESPONSE [$statusCode]$_reset  $_dim$url$_reset  ${duration != null ? '(${duration.inMilliseconds}ms)' : ''}',
    );
    if (body != null) {
      final pretty = _prettyJson(body);
      final lines = pretty.split('\n');
      final preview = lines.length > 12
          ? '${lines.take(12).join('\n')}\n$_dim… (${lines.length - 12} more lines)$_reset'
          : pretty;
      buffer.writeln('$_green  ┃$_reset $preview');
    }
    _print(buffer.toString());
  }

  static void apiError(
    String url,
    Object error, {
    StackTrace? stackTrace,
    int? statusCode,
  }) {
    _print(
      '$_red╔══════════════════════════════════════════════════════════$_reset',
    );
    _print('$_red║ ❌ API ERROR$_reset  $_dim[${_time()}]$_reset');
    _print('$_red║$_reset URL: $url');
    if (statusCode != null) _print('$_red║$_reset Status: $statusCode');
    _print('$_red║$_reset Error: $error');
    if (stackTrace != null) {
      _print(
        '$_red║$_reset $_dim${stackTrace.toString().split('\n').take(3).join('\n')}$_reset',
      );
    }
    _print(
      '$_red╚══════════════════════════════════════════════════════════$_reset',
    );
  }

  static void navigation(String action, String route, {String? from}) {
    final fromPart = from != null ? '$_dim$from$_reset $_magenta→$_reset ' : '';
    _print(
      '$_magenta➜ NAVIGATION$_reset  $_dim[${_time()}]$_reset  $fromPart$_bold$route$_reset  $_dim($action)$_reset',
    );
  }

  static void state(
    String provider,
    String event, {
    Map<String, dynamic>? data,
  }) {
    _print(
      '$_white⚡ STATE$_reset  $_dim[${_time()}]$_reset  $_bold$provider$_reset.$event',
    );
    if (data != null) _print('$_white  └─$_reset $_dim${_redact(data)}$_reset');
  }

  static void info(String message, {String? tag}) {
    final prefix = tag != null ? '[$tag] ' : '';
    _print('$_goldℹ️  INFO$_reset  $_dim[${_time()}]$_reset  $prefix$message');
  }

  static void warning(String message) =>
      _print('$_yellow⚠️  WARN$_reset  $_dim[${_time()}]$_reset  $message');

  static void error(String message, [Object? e, StackTrace? stackTrace]) {
    _print('$_red💥 ERROR$_reset  $_dim[${_time()}]$_reset  $message');
    if (e != null) _print('$_red  └─$_reset $e');
    if (stackTrace != null) {
      _print(
        '$_red  └─$_reset $_dim${stackTrace.toString().split('\n').take(2).join('\n')}$_reset',
      );
    }
  }

  static void success(String message) =>
      _print('$_green✓ SUCCESS$_reset  $_dim[${_time()}]$_reset  $message');
}
