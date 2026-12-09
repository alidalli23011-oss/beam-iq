import 'package:flutter/material.dart';

import '../beam_language.dart';
import '../lab_theme.dart';

class StepByStepSolutionTile extends StatelessWidget {
  const StepByStepSolutionTile({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LabCard(
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          iconColor: LabColors.teal,
          collapsedIconColor: LabColors.muted,
          leading: Icon(Icons.functions_rounded, color: LabColors.amber),
          title: Text(
            context.beamText('خطوات الحل التفصيلية', 'Step-by-Step Solution'),
            style: TextStyle(
              color: LabColors.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          children: children,
        ),
      ),
    );
  }
}
