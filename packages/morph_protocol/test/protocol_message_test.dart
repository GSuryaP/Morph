import 'package:morph_protocol/morph_protocol.dart';
import 'package:test/test.dart';

void main() {
  test('encodes and decodes MorphMessage v1', () {
    const msg = MorphMessage(
      type: MorphMessageTypes.heartbeat,
      deviceId: 'android-1',
      timestampMs: 1700000000000,
      nonce: 'abc-123',
      payload: {'battery': 88},
    );

    final decoded = MorphMessage.decode(msg.encode());
    expect(decoded.version, 1);
    expect(decoded.type, MorphMessageTypes.heartbeat);
    expect(decoded.deviceId, 'android-1');
    expect(decoded.payload['battery'], 88);
  });
}

