import 'dart:convert';

const workspaceFormat = 'beam-project';
const workspaceVersion = 1;
const workspaceQueryParameter = 'beamProject';

String encodeWorkspace(Map<String, Object?> data) =>
    base64UrlEncode(utf8.encode(jsonEncode(data))).replaceAll('=', '');

Map<String, dynamic> decodeWorkspace(String encoded) {
  final normalized = base64Url.normalize(encoded);
  final decoded = jsonDecode(utf8.decode(base64Url.decode(normalized)));
  if (decoded is! Map<String, dynamic> ||
      decoded['format'] != workspaceFormat ||
      decoded['version'] != workspaceVersion ||
      decoded['tool'] is! String ||
      decoded['data'] is! Map<String, dynamic>) {
    throw const FormatException('Invalid BEAM project file.');
  }
  return decoded;
}

Map<String, dynamic>? workspaceFromCurrentUrl() {
  final value = Uri.base.queryParameters[workspaceQueryParameter];
  if (value == null || value.isEmpty) return null;
  return decodeWorkspace(value);
}
