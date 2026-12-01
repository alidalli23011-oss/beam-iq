import 'workspace_io_stub.dart'
    if (dart.library.html) 'workspace_io_web.dart'
    as platform;

Future<String?> importWorkspaceJson() => platform.importWorkspaceJson();
