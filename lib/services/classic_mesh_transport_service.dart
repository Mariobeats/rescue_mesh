import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../models/rescue_message.dart';
import 'incoming_message_service.dart';

class ClassicMeshTransportService {
  static const MethodChannel _methodChannel = MethodChannel(
    'rescue_mesh/classic_mesh',
  );
  static const EventChannel _incomingChannel = EventChannel(
    'rescue_mesh/classic_mesh/incoming',
  );

  static StreamSubscription<dynamic>? _incomingSubscription;
  static final Set<String> _processedMessageIds = {};

  static Future<void> start({
    Future<void> Function(RescueMessage message)? onMessage,
  }) async {
    await _incomingSubscription?.cancel();

    _incomingSubscription = _incomingChannel.receiveBroadcastStream().listen(
      (event) async {
        if (event is! String || event.isEmpty) return;

        try {
          final message = RescueMessage.fromJson(jsonDecode(event));

          if (_processedMessageIds.contains(message.messageId)) return;
          _processedMessageIds.add(message.messageId);

          if (onMessage != null) {
            await onMessage(message);
          } else {
            await IncomingMessageService.processIncomingMessage(message);
          }
        } catch (e) {
          debugPrint('Invalid classic mesh packet: $e');
        }
      },
      onError: (error) {
        debugPrint('Classic mesh incoming stream unavailable: $error');
      },
    );

    try {
      await _methodChannel.invokeMethod<void>('startForegroundService');
      await _methodChannel.invokeMethod<void>('startServer');
    } on MissingPluginException catch (e) {
      debugPrint('Classic mesh transport unavailable: $e');
    } on PlatformException catch (e) {
      debugPrint('Classic mesh transport failed to start: ${e.message}');
    }
  }

  static Future<bool> sendMessage(
    String bluetoothAddress,
    RescueMessage message,
  ) async {
    try {
      final result = await _methodChannel
          .invokeMethod<bool>('sendMessage', {
            'address': bluetoothAddress,
            'message': jsonEncode(message.toJson()),
          })
          .timeout(const Duration(seconds: 12));

      return result ?? false;
    } catch (e) {
      debugPrint('Classic mesh send failed: $e');
      return false;
    }
  }

  static Future<void> stop() async {
    await _incomingSubscription?.cancel();
    _incomingSubscription = null;

    try {
      await _methodChannel.invokeMethod<void>('stopServer');
    } catch (_) {}
  }
}
