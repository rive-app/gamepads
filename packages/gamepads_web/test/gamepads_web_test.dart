@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_test/flutter_test.dart';
import 'package:gamepads_platform_interface/api/gamepad_event.dart';
import 'package:gamepads_web/gamepads_web.dart';
import 'package:web/web.dart' as web;

void main() {
  const byLetter = ['button 1', 'button 0', 'button 3', 'button 2'];
  const byPosition = ['button 0', 'button 1', 'button 2', 'button 3'];

  for (final (id, keys) in [
    ('Pro Controller Extended Gamepad', byLetter),
    ('Joy-Con (L/R) Extended Gamepad', byLetter),
    (
      'Pro Controller (STANDARD GAMEPAD Vendor: 057e Product: 2009)',
      byPosition,
    ),
    ('Xbox Wireless Controller Extended Gamepad', byPosition),
  ]) {
    test('reports the face buttons of $id by position', () async {
      final plugin = GamepadsWeb();
      final pressed = <String>[];
      plugin.gamepadEventsStream
          .where((e) => e.type == KeyType.button && e.value == 1)
          .listen((e) => pressed.add(e.key));

      for (var button = 0; button < 4; button++) {
        _connect(id, pressedButton: button);
        plugin.updateGamepadsStatus();
      }
      await pumpEventQueue();

      expect(pressed, keys);
    });
  }
}

void _connect(String id, {required int pressedButton}) {
  final pad = {
    'id': id,
    'index': 0,
    'buttons': [
      for (var i = 0; i < 17; i++) {'value': i == pressedButton ? 1 : 0},
    ],
    'axes': [0, 0, 0, 0],
  }.jsify();
  (web.window.navigator as JSObject)['getGamepads'] = (() => [pad].toJS).toJS;
}
