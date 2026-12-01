import 'package:civil_lab/utils/workspace_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('workspace payload round-trips through URL-safe base64', () {
    final workspace = {
      'format': workspaceFormat,
      'version': workspaceVersion,
      'tool': 'beam_solver',
      'data': {'span': '6.5', 'loadMode': 'point'},
    };

    final decoded = decodeWorkspace(encodeWorkspace(workspace));

    expect(decoded, workspace);
  });

  test('workspace decoder rejects unsupported or malformed projects', () {
    expect(
      () => decodeWorkspace(
        encodeWorkspace({
          'format': workspaceFormat,
          'version': 99,
          'tool': 'beam_solver',
          'data': <String, Object?>{},
        }),
      ),
      throwsFormatException,
    );
    expect(() => decodeWorkspace('not-json'), throwsFormatException);
  });
}
