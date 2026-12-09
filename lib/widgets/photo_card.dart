import 'package:material_ui/material_ui.dart';

import '../data/photos.dart';
import '../l10n/lang.dart';
import '../theme.dart';

/// A real photo bundled in assets/photos/, with what it shows and its licence credit.
/// Tap it to see it full screen and zoom in.
class PhotoCard extends StatelessWidget {
  const PhotoCard(this.photoKey, {super.key});
  final String photoKey;

  /// Whether [key] names a bundled photo.
  static bool has(String? key) => key != null && photos.containsKey(key);

  String get _path => 'assets/photos/$photoKey.jpg';

  @override
  Widget build(BuildContext context) {
    final info = photos[photoKey];
    if (info == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => _PhotoView(path: _path, caption: tr(info.caption), credit: info.credit)),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Stack(fit: StackFit.expand, children: [
                Image.asset(_path, fit: BoxFit.cover, errorBuilder: (_, _, _) => const ColoredBox(color: Color(0xFFE6E9F0))),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.45), borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.zoom_out_map, size: 16, color: Colors.white),
                  ),
                ),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(tr(info.caption), style: const TextStyle(fontSize: 13, height: 1.4, color: AppColors.ink, fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text('${tr('Photo')}: ${info.credit}', style: const TextStyle(fontSize: 11, height: 1.35, color: AppColors.grey)),
      ],
    );
  }
}

class _PhotoView extends StatelessWidget {
  const _PhotoView({required this.path, required this.caption, required this.credit});
  final String path;
  final String caption;
  final String credit;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white, elevation: 0),
      body: Column(children: [
        Expanded(
          child: InteractiveViewer(
            maxScale: 5,
            child: Center(child: Image.asset(path, fit: BoxFit.contain)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(caption, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.4, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('${tr('Photo')}: $credit', style: const TextStyle(color: Colors.white70, fontSize: 11.5, height: 1.35)),
          ]),
        ),
      ]),
    );
  }
}
