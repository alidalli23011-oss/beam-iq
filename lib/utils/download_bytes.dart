import 'download_bytes_stub.dart'
    if (dart.library.html) 'download_bytes_web.dart'
    as platform;

Future<void> downloadBytesFile(
  String filename,
  List<int> bytes,
  String mimeType,
) => platform.downloadBytesFile(filename, bytes, mimeType);
