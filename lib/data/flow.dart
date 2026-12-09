/// How the chapters build on each other, so a learner can step back to a building block
/// they have not met yet, and step forward to the next chapter when they are done.
///
/// Key: module id. Value: the earlier chapters this one uses, each with the idea it borrows.
/// The "why" text is translated through l10n (see hi.dart).
const prerequisites = <String, List<(String, String)>>{
  // Mechanical basics
  'mb-02': [('mb-01', 'Force and mass, the reason things speed up')],
  'mb-03': [('mb-01', 'What a force is and its unit, the newton')],
  'mb-04': [('mb-01', 'F = m × a, the straight-line version of the same idea'), ('mb-03', 'Torque, the turning push that inertia resists')],
  'mb-05': [('mb-01', 'Force, the push that does the work'), ('mb-02', 'Speed and distance'), ('mb-03', 'Torque, for power in turning machines')],
  'mb-06': [('mb-01', 'Force and its unit, the newton')],
  'mb-07': [('mb-06', 'Stress and strain, the two axes of every material test')],
  'mb-08': [('mb-01', 'Force, weight and the normal force')],
  // Mechanical design
  'md-01': [('mb-06', 'Stress, to check if a part is strong enough'), ('mb-07', 'Strength, stiffness and ductility of materials')],
  'md-02': [('md-01', 'Steel grades, aluminium and plastics')],
  'md-03': [('md-01', 'Which materials are easy or hard to machine')],
  'md-04': [('md-02', 'Sheet metal and flat patterns')],
  'md-05': [('md-03', 'How parts are made, so you know what a drawing asks for')],
  'md-06': [('md-05', 'Views and how a dimension is written on a drawing'), ('md-03', 'How accurately each machine can work')],
  'md-07': [('md-05', 'Reading views and the title block'), ('md-06', 'Size tolerances, which GD&T builds on')],
  'md-10': [('md-07', 'Datums and the feature control frame'), ('md-06', 'Hole and shaft sizes, for MMC')],
  'md-08': [('md-01', 'Steel and aluminium grades'), ('md-03', 'Surface finish and grinding')],
  'md-09': [('md-02', 'Sheet metal and welding'), ('md-03', 'Machining processes'), ('md-06', 'Tolerances, and what tight ones cost')],
};
