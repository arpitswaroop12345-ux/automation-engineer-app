import 'package:flutter/foundation.dart';

import 'modules.dart';
import 'parts.dart';
import 'seed_content.dart';
import 'seed_parts.dart';

/// Whether the lessons, quiz and BOPs are built into this APK.
///
/// - Play Store and tester builds (release): **no**. Content comes only from Firebase, so a copied APK
///   carries none of it. Because this is a compile-time constant, the compiler drops the seed files entirely.
/// - Admin build (`flutter build apk --dart-define=ADMIN_BUILD=true`): yes, to upload it with
///   Profile → Upload learning content.
/// - Debug runs and tests: yes.
const kBundledContent = !kReleaseMode || bool.fromEnvironment('ADMIN_BUILD');

List<LearningModule> get bundledModules => kBundledContent ? seedModules : const [];
List<Lesson> get bundledLessons => kBundledContent ? seedLessons : const [];
List<Part> get bundledParts => kBundledContent ? seedParts : const [];
