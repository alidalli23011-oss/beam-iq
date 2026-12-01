import 'dart:async';

import 'package:web/web.dart' as web;

Future<String?> importWorkspaceJson() async {
  final input = web.document.createElement('input') as web.HTMLInputElement
    ..type = 'file'
    ..accept = '.json,application/json';
  final selected = Completer<web.File?>();
  final change = input.onChange.listen((_) {
    if (!selected.isCompleted) {
      selected.complete(input.files?.item(0));
    }
  });
  web.document.body?.appendChild(input);
  try {
    input.click();
    final file = await selected.future;
    if (file == null) return null;
    final reader = web.FileReader();
    final loaded = Completer<void>();
    final subscription = reader.onLoadEnd.listen((_) {
      if (!loaded.isCompleted) loaded.complete();
    });
    reader.readAsText(file);
    await loaded.future;
    await subscription.cancel();
    if (reader.error != null) {
      throw StateError('Could not read the selected project file.');
    }
    return reader.result?.toString();
  } finally {
    await change.cancel();
    input.remove();
  }
}
