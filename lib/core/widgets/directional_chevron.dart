import 'package:material_ui/material_ui.dart';

/// A chevron that points toward the end of the line (right in LTR, left in RTL).
class DirectionalChevron extends StatelessWidget {
  const DirectionalChevron({super.key, this.color, this.size = 22});

  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Icon(
      isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
      color: color,
      size: size,
    );
  }
}
