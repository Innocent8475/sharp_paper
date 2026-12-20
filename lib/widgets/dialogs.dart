import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/type.dart';
import 'buttons.dart';
import 'sharp_box.dart';

Future<String?> showTextPrompt(
  BuildContext context, {
  required String title,
  required String initial,
  required String action,
}) {
  final c = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    barrierColor: Palette.modalScrim,
    builder: (ctx) {
      final sp = SP.of(ctx);
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(28),
        child: SharpBox(
          color: sp.surface,
          shadow: const Offset(6, 6),
          shadowColor: Palette.orange,
          radius: 6,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: ui(22, w: 800, color: sp.ink, ls: -0.4)),
              const SizedBox(height: 14),
              SharpBox(
                shadow: Offset.zero,
                radius: 6,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: TextField(
                  controller: c,
                  autofocus: true,
                  style: ui(17, w: 600, color: sp.ink),
                  cursorColor: Palette.orange,
                  decoration: const InputDecoration(border: InputBorder.none),
                  onSubmitted: (v) => Navigator.pop(ctx, v),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: SharpButton(
                      label: 'Cancel',
                      kind: BtnKind.outline,
                      height: 48,
                      onTap: () => Navigator.pop(ctx),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: SharpButton(
                      label: action,
                      height: 48,
                      onTap: () => Navigator.pop(ctx, c.text),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<bool> showConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
}) async {
  final r = await showDialog<bool>(
    context: context,
    barrierColor: Palette.modalScrim,
    builder: (ctx) {
      final sp = SP.of(ctx);
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        insetPadding: const EdgeInsets.all(28),
        child: SharpBox(
          color: sp.surface,
          shadow: const Offset(6, 6),
          shadowColor: Palette.orange,
          radius: 6,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: ui(22, w: 800, color: sp.ink, ls: -0.4)),
              const SizedBox(height: 8),
              Text(message, style: ui(16, w: 500, color: sp.inkDim, h: 1.4)),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: SharpButton(
                      label: 'Cancel',
                      kind: BtnKind.outline,
                      height: 48,
                      onTap: () => Navigator.pop(ctx, false),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: SharpButton(
                      label: action,
                      height: 48,
                      onTap: () => Navigator.pop(ctx, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return r ?? false;
}
