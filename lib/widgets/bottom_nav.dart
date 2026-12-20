import 'package:material_ui/material_ui.dart';
import 'package:iconsax_plus/iconsax_plus.dart';

import '../theme/tokens.dart';
import '../theme/type.dart';
import '../utils/insets.dart';

class SharpBottomNav extends StatelessWidget {
  const SharpBottomNav({super.key, required this.index, required this.onChanged});
  final int index;
  final ValueChanged<int> onChanged;

  static const _items = [
    (IconsaxPlusBroken.home_2, 'Home'),
    (IconsaxPlusBroken.folder_2, 'Files'),
    (IconsaxPlusBroken.setting_2, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final sp = SP.of(context);
    final ins = safeInsets(context);
    return Container(
      padding: EdgeInsets.only(bottom: ins.bottom),
      decoration: BoxDecoration(
        color: sp.surface,
        border: Border(top: BorderSide(color: sp.border, width: 2)),
      ),
      child: SizedBox(
        height: 68,
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(i),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _items[i].$1,
                        size: 26,
                        color: i == index ? sp.ink : sp.inkDim.withValues(alpha: 0.75),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _items[i].$2,
                        style: ui(
                          12.5,
                          w: i == index ? 800 : 500,
                          color: i == index ? sp.ink : sp.inkDim.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
