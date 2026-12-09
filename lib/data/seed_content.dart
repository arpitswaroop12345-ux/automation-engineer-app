import 'photos.dart';
import 'study_more_basics.dart';
import 'study_more_elec.dart';
import 'modules.dart';
import 'seed_courses.dart';
import 'seed_elec_auto.dart';
import 'seed_design_more.dart';
import 'seed_prod.dart';

export 'seed_elec_auto.dart';
export 'seed_design_more.dart';
export 'seed_prod.dart';

/// Starting content for the Electrical track, written from the
/// "Industrial Control Circuits" slides. The admin uploads this to Firestore
/// from the Profile tab; after that the app reads it from Firestore.
/// Pro lessons are not uploaded until paid plans exist, so nobody can read them for free.
const autoModules = <LearningModule>[
  LearningModule(id: 'el-01', number: 1, title: 'What is industrial automation?', meta: 'Layers, signals, 4–20 mA, closed loop · 9 min', tier: Tier.free),
  LearningModule(id: 'el-02', number: 2, title: 'The control cabinet and its devices', meta: 'Devices, drawing letters, 24 V supply, panel heat · 11 min', tier: Tier.free),
  LearningModule(id: 'el-03', number: 3, title: 'Contactors: NO, NC and terminal numbers', meta: 'Coil, contacts, AC-3, choosing one · 11 min', tier: Tier.free),
  LearningModule(id: 'el-04', number: 4, title: 'Motor protection: MPCB and overload relay', meta: 'Overload, short circuit, trip class, kA · 12 min', tier: Tier.free),
  LearningModule(id: 'el-05', number: 5, title: 'Induction motor and the rating plate', meta: 'Slip, plate, star or delta, VFD, IE class · 12 min', tier: Tier.free),
  LearningModule(id: 'el-06', number: 6, title: 'Direct-on-Line starting', meta: 'Power and control circuit, fail-safe · 11 min', tier: Tier.free),
  LearningModule(id: 'el-07', number: 7, title: 'Reversing starter with interlocks', meta: 'Electrical, push-button and mechanical interlocks · 11 min', tier: Tier.free),
  LearningModule(id: 'el-08', number: 8, title: 'Timer relays: on-delay and off-delay', meta: 'Timing diagrams, terminal numbers, functions · 10 min', tier: Tier.free),
  LearningModule(id: 'el-09', number: 9, title: 'Star-delta starting', meta: 'Current and torque at 1/3, OLR setting · 13 min', tier: Tier.free),
  LearningModule(id: 'el-10', number: 10, title: 'Projects: ventilation, freight lift, pump', meta: 'Fan run-on, lift, star-delta pump · 15 min', tier: Tier.free),
];

/// Every "Study more" page, mechanical and electrical.
const studyMore = <String, List<LessonSection>>{...studyMoreBasics, ...studyMoreElec, ...studyMoreProd};

/// Every course, in display order.
const seedModules = <LearningModule>[...elBasicsModules, ...autoModules, ...meBasicsModules, ...meDesignModules, ...meDesign2Modules, ...meProdModules];
/// All bundled lessons, with their "Study more" pages and section photos (photos.dart) attached.
final seedLessons = <Lesson>[
  for (final l in const [...elBasicsLessons, ...autoLessons, ...meBasicsLessons, ...meDesignLessons, ...meDesign2Lessons, ...meProdLessons]) l.withStudyMore(studyMore).withPhotos(sectionPhotos),
];
