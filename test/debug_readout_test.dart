import 'package:flutter_test/flutter_test.dart';
import 'package:tonde_buibui/ui/debug_readout.dart';

void main() {
  bool requested(String address) =>
      DebugReadout.isRequested(Uri.parse(address));

  test('debug=1 in the address turns the readout on', () {
    expect(requested('https://example.net/?debug=1'), isTrue);
    expect(requested('https://example.net/?debug=1#x'), isTrue);
  });

  test('debug=1 wrapped by LINE in liff.state turns the readout on', () {
    expect(requested('https://example.net/?liff.state=%3Fdebug%3D1'), isTrue);
    expect(
      requested('https://example.net/?liff.state=%2F%3Fdebug%3D1'),
      isTrue,
    );
  });

  test('anything else leaves the readout off', () {
    expect(requested('https://example.net/'), isFalse);
    expect(requested('https://example.net/?debug=0'), isFalse);
    expect(requested('https://example.net/?liff.state=%3Fother%3D1'), isFalse);
    expect(requested('https://example.net/?liff.state=%2F'), isFalse);
  });
}
