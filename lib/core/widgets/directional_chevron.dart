import 'package:material_ui/material_ui.dart';

/// A chevron that points toward the end of the line (right in LTR, left in RTL).
///
/// [Icons.chevron_right_rounded] carries `matchTextDirection`, so the framework
/// already mirrors it for Arabic. Choosing the icon by hand would flip it twice.
class DirectionalChevron extends StatelessWidget {
  const DirectionalChevron({super.key, this.color, this.size = 22});

  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Icon(Icons.chevron_right_rounded, color: color, size: size);
  }
}
