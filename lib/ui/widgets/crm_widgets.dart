import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/crm_models.dart';
import '../../domain/models/deal_stage.dart';
import '../../domain/utils/contact_utils.dart';
import '../../services/pdf_statement_service.dart';

class CrmLogoMark extends StatelessWidget {
  const CrmLogoMark({super.key, this.size = 30});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CrmLogoPainter(accent: context.palette.accent),
      ),
    );
  }
}

class _CrmLogoPainter extends CustomPainter {
  const _CrmLogoPainter({required this.accent});
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bgPaint = Paint()..color = const Color(0xFF0F172A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(w * 0.24)),
      bgPaint,
    );

    final diamond = Path()
      ..moveTo(w * 0.50, h * 0.20)
      ..lineTo(w * 0.77, h * 0.36)
      ..lineTo(w * 0.50, h * 0.52)
      ..lineTo(w * 0.23, h * 0.36)
      ..close();
    canvas.drawPath(diamond, Paint()..color = const Color(0xFF60A5FA));

    final stroke1 = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.08
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path1 = Path()
      ..moveTo(w * 0.23, h * 0.52)
      ..lineTo(w * 0.50, h * 0.67)
      ..lineTo(w * 0.77, h * 0.52);
    canvas.drawPath(path1, stroke1);

    final stroke2 = Paint()
      ..color = accent.withValues(alpha: 0.78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.08
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path2 = Path()
      ..moveTo(w * 0.23, h * 0.67)
      ..lineTo(w * 0.50, h * 0.82)
      ..lineTo(w * 0.77, h * 0.67);
    canvas.drawPath(path2, stroke2);
  }

  @override
  bool shouldRepaint(covariant _CrmLogoPainter oldDelegate) =>
      oldDelegate.accent != accent;
}

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.companyName});
  final String companyName;

  @override
  Widget build(BuildContext context) {
    final title = companyName.trim().isEmpty ? 'CRM TOOL' : companyName.trim();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CrmLogoMark(size: 30),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: title.length > 22 ? 14 : 16.5,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              height: 1.15,
              color: context.palette.text,
            ),
          ),
        ),
      ],
    );
  }
}

class StagePill extends StatelessWidget {
  const StagePill({super.key, required this.stage, this.compact = false});

  final DealStage stage;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 4 : 5,
      ),
      decoration: BoxDecoration(
        color: stage.pillBackgroundColor(brightness),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        compact ? stage.shortLabel : stage.label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: stage.pillTextColor(brightness),
        ),
      ),
    );
  }
}

Future<void> launchExternalSafely(BuildContext context, Uri? uri) async {
  if (uri == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No valid phone number or link available.')),
    );
    return;
  }
  await HapticFeedback.selectionClick();
  var launched = false;
  try {
    launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    launched = false;
  }
  if (!launched && context.mounted) {
    final fallbackText = uri.scheme == 'tel' ? uri.path : uri.toString();
    if (fallbackText.isNotEmpty) {
      await Clipboard.setData(ClipboardData(text: fallbackText));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            uri.scheme == 'tel'
                ? 'Copied $fallbackText to clipboard (no dialer app configured).'
                : 'Copied link to clipboard.',
          ),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not open the external app on this device.'),
      ),
    );
  }
}

void showSavedFileSnackBar(BuildContext context, File file, String label) {
  final isWin = !kIsWeb && Platform.isWindows;
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text('$label saved to ${file.path}'),
        duration: const Duration(seconds: 6),
        action: isWin
            ? SnackBarAction(
                label: 'Open Folder',
                onPressed: () => PdfStatementService.openContainingFolder(file),
              )
            : null,
      ),
    );
}

Future<T?> showCrmSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  final wide = MediaQuery.sizeOf(context).width >= 900;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    constraints: wide ? const BoxConstraints(maxWidth: 680) : null,
    builder: builder,
  );
}

class QuickActionRow extends StatelessWidget {
  const QuickActionRow({
    super.key,
    required this.client,
    required this.deal,
    required this.companyName,
    this.onDone,
    this.onReschedule,
    this.onPay,
  });

  final ClientModel? client;
  final DealModel deal;
  final String companyName;
  final VoidCallback? onDone;
  final VoidCallback? onReschedule;
  final VoidCallback? onPay;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final phoneUri = client != null
        ? ContactUtils.buildCallUri(client!.phone)
        : null;
    final waUri = client != null
        ? ContactUtils.buildWhatsAppUri(
            phone: client!.phone,
            message: ContactUtils.stageWhatsAppMessage(
              client: client!,
              deal: deal,
              companyName: companyName,
            ),
          )
        : null;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _ActionChipBtn(
          icon: Icons.call_outlined,
          label: 'Call',
          color: p.text,
          bg: p.surfaceSoft,
          border: p.border,
          onTap: phoneUri == null
              ? null
              : () => launchExternalSafely(context, phoneUri),
        ),
        _ActionChipBtn(
          icon: Icons.chat_bubble_outline_rounded,
          label: 'WhatsApp',
          color: p.success,
          bg: p.successSoft,
          border: p.success.withValues(alpha: 0.35),
          onTap: waUri == null
              ? null
              : () => launchExternalSafely(context, waUri),
        ),
        if (onPay != null)
          _ActionChipBtn(
            icon: Icons.payments_outlined,
            label: 'Pay',
            color: p.text,
            bg: p.surfaceSoft,
            border: p.border,
            onTap: () {
              HapticFeedback.selectionClick();
              onPay!();
            },
          ),
        if (onDone != null && !deal.stage.isClosed)
          _ActionChipBtn(
            icon: Icons.check_circle_outline_rounded,
            label: 'Done',
            color: p.accent,
            bg: p.accentSoft,
            border: p.accent.withValues(alpha: 0.35),
            onTap: () {
              HapticFeedback.selectionClick();
              onDone!();
            },
          ),
        if (onReschedule != null && deal.stage != DealStage.lost)
          _ActionChipBtn(
            icon: Icons.schedule_rounded,
            label: 'Schedule',
            color: p.text,
            bg: p.surfaceSoft,
            border: p.border,
            onTap: () {
              HapticFeedback.selectionClick();
              onReschedule!();
            },
          ),
      ],
    );
  }
}

class _ActionChipBtn extends StatelessWidget {
  const _ActionChipBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.bg,
    required this.border,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color bg;
  final Color border;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: onTap == null ? bg.withValues(alpha: 0.45) : bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: onTap == null ? color.withValues(alpha: 0.4) : color,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: onTap == null ? color.withValues(alpha: 0.4) : color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: p.surfaceSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: p.muted, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: p.muted),
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
