/// The two big learning areas and their sub-sections.
/// Each domain has a basics course, an engineer course and a BOP (bought-out parts) library.
library;
import '../l10n/lang.dart';

enum Domain {
  electrical('Electrical', 'Basics, automation engineering and bought-out parts'),
  mechanical('Mechanical', 'Basics, design engineering, production & quality, and bought-out parts');

  const Domain(this._title, this._sub);
  final String _title;
  final String _sub;
  String get title => tr(_title);
  String get sub => tr(_sub);
}

class Track {
  const Track(this.id, this.domain, this._label, this._title, this._sub);
  final String id;
  final Domain domain;

  /// Small caps line above the title, e.g. "ELECTRICAL · BASICS".
  final String _label;
  final String _title;
  final String _sub;
  String get label => tr(_label);
  String get title => tr(_title);
  String get sub => tr(_sub);
}

const tracks = <Track>[
  Track('el-basics', Domain.electrical, 'ELECTRICAL · BASICS', 'Basic electrical & electronics',
      'Current, voltage, power, AC and 3-phase, components and safe measuring.'),
  Track('el-auto', Domain.electrical, 'ELECTRICAL · ENGINEER', 'Automation electrical engineer',
      'Control panels, contactors, motor protection and starters — the groundwork before PLCs.'),
  Track('me-basics', Domain.mechanical, 'MECHANICAL · BASICS', 'Basic mechanics',
      'Force, motion, torque, inertia, work and power, stress, pressure and how materials fail.'),
  Track('me-design', Domain.mechanical, 'MECHANICAL · ENGINEER', 'Mechanical design engineer',
      'Material selection, fabrication, machining, laser cutting, drawings, tolerances, GD&T and finishes.'),
  Track('me-prod', Domain.mechanical, 'MECHANICAL · PRODUCTION', 'Production & quality engineer',
      'How parts are made in volume, measured and kept good: processes, metrology, SPC, PPAP, 8D, lean and maintenance.'),
];

Track trackById(String id) => tracks.firstWhere((t) => t.id == id, orElse: () => tracks[1]);

/// Old documents used 'electrical' for the automation course.
String normaliseTrack(String? id) => id == null || id == 'electrical' ? 'el-auto' : id;
