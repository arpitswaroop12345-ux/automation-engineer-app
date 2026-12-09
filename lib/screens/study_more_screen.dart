import 'package:material_ui/material_ui.dart';

import '../data/modules.dart';
import '../main.dart';
import '../theme.dart';
import '../widgets/body_text.dart';
import '../widgets/common.dart';
import '../widgets/formula_box.dart';
import '../widgets/part_animations.dart';
import '../widgets/photo_card.dart';
import '../l10n/lang.dart';
import 'ai_tutor_screen.dart' show TutorTopic;

/// "Study more" for one subtopic of a lesson: a deeper explanation, up to B.Tech level,
/// with an AI tutor button that already knows which topic the student is reading.
class StudyMoreScreen extends StatelessWidget {
  const StudyMoreScreen({super.key, required this.lesson, required this.section, required this.moduleNumber});
  final Lesson lesson;
  final LessonSection section;
  final int moduleNumber;

  static Future<void> open(BuildContext context, {required Lesson lesson, required LessonSection section, required int moduleNumber}) => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => StudyMoreScreen(lesson: lesson, section: section, moduleNumber: moduleNumber),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final parts = section.more;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SquareIconButton(icon: Icons.arrow_back, tooltip: tr('Back to the lesson'), onPressed: () => Navigator.pop(context)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          trf('Study more · Module {n}', {'n': moduleNumber}),
                          style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primary),
                        ),
                        const SizedBox(height: 2),
                        Text(section.heading, style: const TextStyle(fontSize: 19, height: 1.25, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: AppColors.blueSoft, borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.school_outlined, size: 20, color: AppColors.blueText),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            tr(
                              'A deeper explanation of this topic, step by step. Read it after the lesson; ask the AI tutor below if anything is unclear.',
                            ),
                            style: const TextStyle(fontSize: 13.5, height: 1.45, color: AppColors.blueText),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  for (final (i, p) in parts.indexed) ...[
                    if (i > 0)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 20),
                        child: Divider(height: 1, thickness: 1, color: AppColors.line),
                      ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)),
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(p.heading, style: const TextStyle(fontSize: 17, height: 1.3, fontWeight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    BodyText(p.body, style: const TextStyle(fontSize: 14.5, height: 1.6)),
                    if (PhotoCard.has(p.photo)) ...[const SizedBox(height: 12), PhotoCard(p.photo!)],
                    for (final f in p.formulas) ...[const SizedBox(height: 10), FormulaBox(f)],
                    if (p.diagram != null && partAnimation(p.diagram!) != null) ...[
                      const SizedBox(height: 12),
                      AppCard(padding: const EdgeInsets.all(12), child: partAnimation(p.diagram!)!),
                      if (p.caption != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(p.caption!, style: const TextStyle(fontSize: 12.5, color: AppColors.grey, height: 1.4)),
                        ),
                    ],
                    const SizedBox(height: 22),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppColors.line)),
              ),
              child: AppButton(
                label: tr('Ask AI about this topic'),
                leading: Icons.auto_awesome,
                onPressed: () => Navigator.pushNamed(context, Routes.ai, arguments: TutorTopic(lesson, section)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
