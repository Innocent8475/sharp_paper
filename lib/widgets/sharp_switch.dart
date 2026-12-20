import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import '../theme/type.dart';
import 'sharp_box.dart';

class SharpSwitch extends StatelessWidget {
  const SharpSwitch({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        width: 54,
        height: 30,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? Palette.teal : sp.ink.withValues(alpha: 0.18),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: sp.border, width: 2),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: Palette.paper,
              shape: BoxShape.circle,
              border: Border.all(color: Palette.navy, width: 2),
            ),
          ),
        ),
      ),
    );
  }
}

/// System | Light | Dark style segmented control.
class SharpSegmented<T> extends StatelessWidget {
  const SharpSegmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    final entries = options.entries.toList();
    return SharpBox(
      shadow: Offset.zero,
      radius: 6,
      color: sp.surface,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: IntrinsicHeight(
          child: Row(
            children: [
              for (var i = 0; i < entries.length; i++) ...[
                if (i > 0) Container(width: 2, color: sp.border),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(entries[i].key),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      height: 44,
                      alignment: Alignment.center,
                      color: entries[i].key == value ? sp.primary : Colors.transparent,
                      child: Text(
                        entries[i].value,
                        style: ui(
                          15,
                          w: entries[i].key == value ? 700 : 500,
                          color: entries[i].key == value ? sp.onPrimary : sp.ink,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
