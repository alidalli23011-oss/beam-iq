import 'download_stub.dart'
    if (dart.library.html) 'download_web.dart'
    as platform;

Future<void> downloadTextFile(
  String filename,
  String contents,
  String mimeType,
) => platform.downloadTextFile(filename, contents, mimeType);
