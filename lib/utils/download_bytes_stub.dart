Future<void> downloadBytesFile(
  String filename,
  List<int> bytes,
  String mimeType,
) => Future<void>.error(
  UnsupportedError('File downloads are available in the web application.'),
);
