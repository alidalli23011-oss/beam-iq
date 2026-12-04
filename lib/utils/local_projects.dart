import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

const localProjectsKey = 'beam_iq_local_projects_v1';

class SavedProject {
  const SavedProject({
    required this.id,
    required this.name,
    required this.tool,
    required this.data,
    required this.savedAt,
  });

  final String id;
  final String name;
  final String tool;
  final Map<String, dynamic> data;
  final DateTime savedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'tool': tool,
    'data': data,
    'savedAt': savedAt.toIso8601String(),
  };

  factory SavedProject.fromJson(Object? source) {
    if (source is! Map<String, dynamic> ||
        source['id'] is! String ||
        source['name'] is! String ||
        source['tool'] is! String ||
        source['data'] is! Map<String, dynamic> ||
        source['savedAt'] is! String) {
      throw const FormatException('Invalid saved BEAM project.');
    }
    final savedAt = DateTime.tryParse(source['savedAt'] as String);
    if (savedAt == null) {
      throw const FormatException('Invalid saved project date.');
    }
    return SavedProject(
      id: source['id'] as String,
      name: source['name'] as String,
      tool: source['tool'] as String,
      data: source['data'] as Map<String, dynamic>,
      savedAt: savedAt,
    );
  }
}

Future<List<SavedProject>> loadLocalProjects() async {
  final preferences = await SharedPreferences.getInstance();
  final encoded = preferences.getStringList(localProjectsKey) ?? const [];
  return encoded
      .map((item) => SavedProject.fromJson(jsonDecode(item)))
      .toList(growable: false);
}

Future<void> saveLocalProject({
  required String name,
  required String tool,
  required Map<String, Object?> data,
}) async {
  final projects = await loadLocalProjects();
  final now = DateTime.now();
  final project = SavedProject(
    id: '${now.microsecondsSinceEpoch}',
    name: name,
    tool: tool,
    data: Map<String, dynamic>.from(data),
    savedAt: now,
  );
  final preferences = await SharedPreferences.getInstance();
  await preferences.setStringList(localProjectsKey, [
    jsonEncode(project.toJson()),
    ...projects.map((item) => jsonEncode(item.toJson())),
  ]);
}

Future<void> deleteLocalProject(String id) async {
  final projects = await loadLocalProjects();
  final preferences = await SharedPreferences.getInstance();
  await preferences.setStringList(
    localProjectsKey,
    projects
        .where((project) => project.id != id)
        .map((project) => jsonEncode(project.toJson()))
        .toList(growable: false),
  );
}
