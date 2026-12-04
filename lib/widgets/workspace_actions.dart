import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/download_text.dart';
import '../utils/local_projects.dart';
import '../utils/workspace_data.dart';
import '../utils/workspace_io.dart';

class WorkspaceActions extends StatelessWidget {
  const WorkspaceActions({
    required this.tool,
    required this.data,
    required this.onImport,
    this.isArabic = true,
    super.key,
  });

  final String tool;
  final Map<String, Object?> data;
  final Future<void> Function(Map<String, dynamic> data) onImport;
  final bool isArabic;

  Map<String, Object?> get _project => {
    'format': workspaceFormat,
    'version': workspaceVersion,
    'tool': tool,
    'data': data,
  };

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: PopupMenuButton<String>(
      tooltip: isArabic ? 'حفظ ومشاركة المشروع' : 'Save and share project',
      onSelected: (action) => _run(context, action),
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'local',
          child: Text(isArabic ? 'حفظ في مشاريعي' : 'Save to My Projects'),
        ),
        PopupMenuItem(
          value: 'share',
          child: Text(isArabic ? 'نسخ رابط المشاركة' : 'Copy share link'),
        ),
        PopupMenuItem(
          value: 'save',
          child: Text(isArabic ? 'حفظ ملف مشروع JSON' : 'Save JSON project'),
        ),
        PopupMenuItem(
          value: 'open',
          child: Text(isArabic ? 'فتح ملف مشروع' : 'Open project file'),
        ),
      ],
      child: Chip(
        avatar: const Icon(Icons.folder_shared_outlined, size: 17),
        label: Text(isArabic ? 'حفظ / مشاركة' : 'Save / Share'),
        visualDensity: VisualDensity.compact,
      ),
    ),
  );

  Future<void> _run(BuildContext context, String action) async {
    try {
      switch (action) {
        case 'local':
          final name = await showDialog<String>(
            context: context,
            builder: (_) => _SaveProjectDialog(isArabic: isArabic),
          );
          if (name == null) return;
          if (name.trim().isEmpty) {
            throw const FormatException('Project name cannot be empty.');
          }
          await saveLocalProject(name: name.trim(), tool: tool, data: data);
          if (context.mounted) {
            _showMessage(
              context,
              isArabic
                  ? 'حُفظ المشروع على هذا الجهاز'
                  : 'Project saved locally',
            );
          }
        case 'share':
          final uri = Uri.base.replace(
            queryParameters: {
              ...Uri.base.queryParameters,
              workspaceQueryParameter: encodeWorkspace(_project),
            },
          );
          await Clipboard.setData(ClipboardData(text: uri.toString()));
          if (context.mounted) {
            _showMessage(
              context,
              isArabic ? 'تم نسخ رابط المشروع' : 'Project link copied',
            );
          }
        case 'save':
          await downloadTextFile(
            'beam_${tool}_project.json',
            const JsonEncoder.withIndent('  ').convert(_project),
            'application/json;charset=utf-8',
          );
        case 'open':
          final json = await importWorkspaceJson();
          if (json == null) return;
          final project = decodeWorkspace(base64UrlEncode(utf8.encode(json)));
          if (project['tool'] != tool) {
            throw const FormatException(
              'The selected project belongs to a different tool.',
            );
          }
          await onImport(project['data'] as Map<String, dynamic>);
          if (context.mounted) {
            _showMessage(
              context,
              isArabic ? 'تم فتح ملف المشروع' : 'Project loaded',
            );
          }
      }
    } catch (error) {
      if (context.mounted) {
        _showMessage(
          context,
          isArabic ? 'تعذر تنفيذ العملية: $error' : 'Operation failed: $error',
        );
      }
    }
  }

  void _showMessage(BuildContext context, String message) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}

class _SaveProjectDialog extends StatefulWidget {
  const _SaveProjectDialog({required this.isArabic});

  final bool isArabic;

  @override
  State<_SaveProjectDialog> createState() => _SaveProjectDialogState();
}

class _SaveProjectDialogState extends State<_SaveProjectDialog> {
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.isArabic ? 'حفظ في مشاريعي' : 'Save to My Projects'),
    content: TextField(
      controller: _nameController,
      autofocus: true,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: widget.isArabic ? 'اسم المشروع' : 'Project name',
        hintText: widget.isArabic
            ? 'مثال: تصميم سقف الطابق الأول'
            : 'e.g. First-floor slab design',
      ),
      onSubmitted: (value) => Navigator.pop(context, value),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text(widget.isArabic ? 'إلغاء' : 'Cancel'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _nameController.text),
        child: Text(widget.isArabic ? 'حفظ' : 'Save'),
      ),
    ],
  );
}
