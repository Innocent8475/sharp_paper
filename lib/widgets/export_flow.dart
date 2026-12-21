import 'package:material_ui/material_ui.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../models/doc.dart';
import '../services/export_service.dart';
import '../theme/tokens.dart';
import '../theme/type.dart';
import '../utils/insets.dart';
import 'paper_screen.dart' show DotPainter;
import 'sharp_box.dart';

const _dark = Color(0xFF0E1527);

enum _Stage { confirm, busy, success, error }

/// Confirmation dialog -> busy -> success toast, all on the dark scrim.
/// Returns true when the export succeeded.
Future<bool> runExportFlow(
  BuildContext context, {
  required Doc doc,
  required ExportFormat format,
  required bool confirm,
  required Future<void> Function() action,
}) async {
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'Export',
    barrierColor: _dark,
    transitionDuration: const Duration(milliseconds: 140),
    transitionBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
    pageBuilder: (_, __, ___) =>
        _ExportDialog(format: format, confirm: confirm, action: action),
  );
  return result ?? false;
}

class _ExportDialog extends StatefulWidget {
  const _ExportDialog({
    required this.format,
    required this.confirm,
    required this.action,
  });
  final ExportFormat format;
  final bool confirm;
  final Future<void> Function() action;

  @override
  State<_ExportDialog> createState() => _ExportDialogState();
}

class _ExportDialogState extends State<_ExportDialog> {
  late _Stage _stage = widget.confirm ? _Stage.confirm : _Stage.busy;
  String _error = 'Export failed';

  @override
  void initState() {
    super.initState();
    if (!widget.confirm) WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    setState(() => _stage = _Stage.busy);
    try {
      await widget.action();
      if (!mounted) return;
      setState(() => _stage = _Stage.success);
    } catch (e) {
      if (!mounted) return;
      _error = 'Export failed';
      setState(() => _stage = _Stage.error);
    }
    await Future<void>.delayed(const Duration(milliseconds: 1700));
    if (mounted) Navigator.of(context).pop(_stage == _Stage.success);
  }

  @override
  Widget build(BuildContext context) {
    final ins = safeInsets(context);
    return PopScope(
      canPop: false,
      child: Material(
        color: _dark,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: DotPainter(const Color(0x14FCF4E3))),
            ),
            if (_stage == _Stage.confirm || (_stage == _Stage.busy && widget.confirm))
              Center(child: _card(context)),
            if (_stage == _Stage.busy && !widget.confirm)
              const Center(child: CircularProgressIndicator(color: Palette.paper)),
            if (_stage == _Stage.success || _stage == _Stage.error)
              Positioned(
                left: 24,
                right: 24,
                bottom: ins.bottom + 56,
                child: Center(
                  child: _Toast(
                    text: _stage == _Stage.success ? 'Export successful!' : _error,
                    ok: _stage == _Stage.success,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: (w - 56).clamp(240, 380)),
      child: Padding(
        padding: const EdgeInsets.only(right: 8, bottom: 8),
        child: SharpBox(
          color: Palette.card,
          borderColor: Palette.navy,
          shadowColor: Palette.orange,
          shadow: const Offset(8, 8),
          radius: 6,
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(IconsaxPlusBroken.document_text, size: 62, color: Palette.orange),
              const SizedBox(height: 14),
              Text('Export to ${widget.format.title}?',
                  textAlign: TextAlign.center,
                  style: ui(25, w: 800, color: Palette.navy, ls: -0.5)),
              const SizedBox(height: 10),
              Text('Your document will be downloaded as ${widget.format.fileNoun}.',
                  textAlign: TextAlign.center,
                  style: ui(16, w: 500, color: Palette.navy, h: 1.4)),
              const SizedBox(height: 22),
              _DialogButton(
                label: 'Export',
                filled: true,
                busy: _stage == _Stage.busy,
                onTap: _run,
              ),
              const SizedBox(height: 12),
              _DialogButton(
                label: 'Cancel',
                filled: false,
                onTap: _stage == _Stage.busy ? null : () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  const _DialogButton({
    required this.label,
    required this.filled,
    required this.onTap,
    this.busy = false,
  });
  final String label;
  final bool filled;
  final VoidCallback? onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SharpBox(
      onTap: busy ? null : onTap,
      height: 52,
      radius: 6,
      color: filled ? Palette.navy : Palette.card,
      borderColor: Palette.navy,
      shadowColor: Palette.navy,
      shadow: const Offset(3, 3),
      child: Center(
        child: busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: Palette.paper),
              )
            : Text(label,
                style: ui(17, w: 700, color: filled ? Palette.paper : Palette.navy)),
      ),
    );
  }
}

class _Toast extends StatelessWidget {
  const _Toast({required this.text, required this.ok});
  final String text;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 6, bottom: 6),
      child: SharpBox(
        color: Palette.card,
        borderColor: Palette.navy,
        shadowColor: Palette.orange,
        shadow: const Offset(6, 6),
        radius: 6,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: ok ? Palette.teal : Palette.orange,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: Palette.navy, width: 2),
              ),
              child: Icon(
                ok ? IconsaxPlusBroken.check : IconsaxPlusBroken.danger,
                size: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 12),
            Text(text, style: ui(16, w: 700, color: Palette.navy)),
          ],
        ),
      ),
    );
  }
}
