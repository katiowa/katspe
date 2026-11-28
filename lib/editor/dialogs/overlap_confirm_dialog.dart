import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/language_controller.dart';
import '../../models/province.dart';
import '../../theme/app_theme.dart';

Future<Set<int>?> showOverlapConfirmDialog(
  BuildContext context,
  LanguageController langController,
  List<ProvinceModel> overlapping,
) async {
  Set<int> selectedToClip = {};
  bool proceed = false;
  bool ignoreClipping = false;
  final allIds = overlapping.map((p) => p.id).toSet();

  await showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (context, setModalState) {
        final isAllSelected =
            allIds.isNotEmpty && selectedToClip.containsAll(allIds);
        final screenSize = MediaQuery.of(context).size;
        final dialogWidth = math.min(screenSize.width - 48.0, 440.0);
        final maxContentHeight = math.min(380.0, screenSize.height * 0.55);

        return AlertDialog(
          backgroundColor: AppTheme.bg2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            side: const BorderSide(color: AppTheme.border),
          ),
          titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
          contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          title: Row(
            children: [
              const Icon(
                Icons.content_cut,
                color: AppTheme.accent,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  langController.get('dialog_overlap_title'),
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          content: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: dialogWidth,
              maxHeight: maxContentHeight,
            ),
            child: SizedBox(
              width: dialogWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    langController.get('dialog_overlap_desc'),
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Flexible(
                    child: Material(
                      color: AppTheme.bg1,
                      clipBehavior: Clip.antiAlias,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                        side: const BorderSide(color: AppTheme.border),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            color: AppTheme.bg3,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${selectedToClip.length} / ${allIds.length}',
                                  style: const TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: allIds.isEmpty
                                      ? null
                                      : () => setModalState(() {
                                            if (isAllSelected) {
                                              selectedToClip.clear();
                                            } else {
                                              selectedToClip.addAll(allIds);
                                            }
                                          }),
                                  style: TextButton.styleFrom(
                                    foregroundColor: isAllSelected
                                        ? AppTheme.textPrimary
                                        : AppTheme.accent,
                                    backgroundColor: isAllSelected
                                        ? AppTheme.bg2
                                        : AppTheme.accentMuted,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    visualDensity: VisualDensity.compact,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppTheme.radiusSm,
                                      ),
                                      side: BorderSide(
                                        color: isAllSelected
                                            ? AppTheme.border
                                            : AppTheme.accent
                                                .withValues(alpha: 0.45),
                                      ),
                                    ),
                                  ),
                                  icon: Icon(
                                    isAllSelected
                                        ? Icons.remove_done
                                        : Icons.done_all,
                                    size: 15,
                                  ),
                                  label: Text(
                                    langController.get(
                                      isAllSelected
                                          ? 'dialog_overlap_unselect_all'
                                          : 'dialog_overlap_select_all',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1, color: AppTheme.border),
                          Flexible(
                            child: ListView.separated(
                              shrinkWrap: true,
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              itemCount: overlapping.length,
                              separatorBuilder: (context, index) =>
                                  const Divider(
                                height: 1,
                                color: AppTheme.borderSubtle,
                              ),
                              itemBuilder: (context, index) {
                                final p = overlapping[index];
                                final isChecked =
                                    selectedToClip.contains(p.id);
                                return CheckboxListTile(
                                  dense: true,
                                  visualDensity: VisualDensity.compact,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  controlAffinity:
                                      ListTileControlAffinity.leading,
                                  activeColor: AppTheme.accent,
                                  checkColor: AppTheme.bg0,
                                  value: isChecked,
                                  onChanged: (v) => setModalState(() {
                                    if (v == true) {
                                      selectedToClip.add(p.id);
                                    } else {
                                      selectedToClip.remove(p.id);
                                    }
                                  }),
                                  title: Row(
                                    children: [
                                      Container(
                                        width: 12,
                                        height: 12,
                                        decoration: BoxDecoration(
                                          color: p.color,
                                          borderRadius:
                                              BorderRadius.circular(3),
                                          border: Border.all(
                                            color: AppTheme.border,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          langController
                                              .get('dialog_overlap_province')
                                              .replaceAll(
                                                '{id}',
                                                p.id.toString(),
                                              ),
                                          style: TextStyle(
                                            color: isChecked
                                                ? AppTheme.textPrimary
                                                : AppTheme.textSecondary,
                                            fontSize: 13,
                                            fontWeight: isChecked
                                                ? FontWeight.w500
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            SizedBox(
              width: dialogWidth,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: dialogWidth),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: AppTheme.textSecondary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                        ),
                        onPressed: () => Navigator.pop(ctx),
                        child: Text(
                          langController.get('dialog_overlap_cancel'),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FilledButton.tonal(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                            onPressed: () {
                              proceed = true;
                              ignoreClipping = true;
                              Navigator.pop(ctx);
                            },
                            child: Text(
                              langController.get('dialog_overlap_ignore'),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          const SizedBox(width: 8),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.accent,
                              foregroundColor: AppTheme.bg0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                            ),
                            onPressed: () {
                              proceed = true;
                              Navigator.pop(ctx);
                            },
                            child: Text(
                              langController.get('dialog_overlap_clip'),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );

  if (!proceed) return null;
  if (ignoreClipping) return {};
  return selectedToClip;
}