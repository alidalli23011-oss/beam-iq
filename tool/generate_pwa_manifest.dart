import 'dart:convert';
import 'dart:io';

Future<void> main() async {
  final webRoot = Directory('build/web');
  if (!await webRoot.exists()) {
    stderr.writeln('Missing build/web. Run flutter build web --release first.');
    exitCode = 1;
    return;
  }

  final buildIdFile = File('${webRoot.path}/.last_build_id');
  final workerFile = File('${webRoot.path}/smart_offline_worker.js');
  final workerTemplateFile = File('web/smart_offline_worker.js');
  if (!await buildIdFile.exists() ||
      !await workerFile.exists() ||
      !await workerTemplateFile.exists()) {
    stderr.writeln(
      'Flutter build metadata or Smart Offline worker is missing.',
    );
    exitCode = 1;
    return;
  }

  final flutterBuildId = (await buildIdFile.readAsString()).trim();
  if (flutterBuildId.isEmpty ||
      !RegExp(r'^[a-fA-F0-9-]+$').hasMatch(flutterBuildId)) {
    stderr.writeln('Flutter produced an invalid build identifier.');
    exitCode = 1;
    return;
  }
  final buildId =
      '$flutterBuildId${DateTime.now().toUtc().microsecondsSinceEpoch.toRadixString(16)}';

  final files = <String>[];
  await for (final entity in webRoot.list(
    recursive: true,
    followLinks: false,
  )) {
    if (entity is! File) continue;
    final relative = entity.path
        .substring(webRoot.path.length + 1)
        .replaceAll(Platform.pathSeparator, '/');
    if (relative == '.last_build_id' ||
        relative == '_headers' ||
        relative == 'pwa-assets.json' ||
        relative == 'smart_offline_worker.js' ||
        relative == 'assets/NOTICES' ||
        relative.endsWith('.map') ||
        relative.endsWith('.symbols') ||
        (relative.startsWith('canvaskit/') &&
            relative != 'canvaskit/canvaskit.js' &&
            relative != 'canvaskit/canvaskit.wasm')) {
      continue;
    }
    files.add(relative);
  }
  files.sort();

  if (!files.contains('index.html') ||
      !files.contains('main.dart.js') ||
      !files.any((file) => file.startsWith('assets/'))) {
    stderr.writeln(
      'The Flutter web output is missing required offline assets.',
    );
    exitCode = 1;
    return;
  }

  final workerSource = await workerTemplateFile.readAsString();
  if (!workerSource.contains('__BUILD_ID__')) {
    stderr.writeln('The Smart Offline worker build marker is missing.');
    exitCode = 1;
    return;
  }
  await workerFile.writeAsString(
    workerSource.replaceAll('__BUILD_ID__', buildId),
  );
  await File('${webRoot.path}/pwa-assets.json').writeAsString(
    const JsonEncoder.withIndent(
      '  ',
    ).convert({'buildId': buildId, 'files': files}),
  );
  stdout.writeln('Prepared ${files.length} offline assets for build $buildId.');
}
