import 'package:material_ui/material_ui.dart';

/// Design tokens: colors from the approved Tahseeli design.
abstract final class AppColors {
  static const primary = Color(0xFF059669);
  static const onPrimary = Color(0xFF000000);
  static const secondary = Color(0xFF10B981);
  static const amber = Color(0xFFB45309);
  static const amberBg = Color(0xFFFEF3C7);
  static const destructive = Color(0xFFDC2626);
  static const redBg = Color(0xFFFEE2E2);
  static const greenBg = Color(0xFFECFDF5);
  static const greenText = Color(0xFF065F46);
  static const background = Color(0xFFF8FAFC);
  static const card = Color(0xFFFFFFFF);
  static const foreground = Color(0xFF0F172A);
  static const muted = Color(0xFF475569);
  static const border = Color(0xFFE1F2ED);

  /// The WhatsApp chat backdrop and outgoing bubble the reminder preview
  /// imitates, so the user sees the message as the client will.
  static const whatsappBackground = Color(0xFFE5DDD2);
  static const whatsappBubble = Color(0xFFE7FFDB);
  static const whatsappBubbleBorder = Color(0xFFC8F0B8);
  static const whatsappText = Color(0xFF111111);
  static const whatsappTime = Color(0xFF667781);
}
