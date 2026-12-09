import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:notice_101/core/theme/app_theme.dart';

Future<void> showAttachmentPreviewSheet(
  BuildContext context, {
  required String label,
  required String url,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final colors = sheetContext.noticeColors;
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            NoticeThemeTokens.spaceLg,
            0,
            NoticeThemeTokens.spaceLg,
            NoticeThemeTokens.spaceXl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.iconTileBg,
                      borderRadius: BorderRadius.circular(
                        NoticeThemeTokens.iconTileRadius,
                      ),
                    ),
                    child: Icon(
                      Icons.attach_file_rounded,
                      color: colors.brandPrimary,
                    ),
                  ),
                  const SizedBox(width: NoticeThemeTokens.spaceMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'attachment_title'.tr(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: colors.mutedInk,
                          ),
                        ),
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: colors.unreadInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: NoticeThemeTokens.spaceMd),
              Text(
                'attachment_preview_note'.tr(),
                style: TextStyle(fontSize: 13.5, color: colors.mutedInk),
              ),
              const SizedBox(height: NoticeThemeTokens.spaceMd),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(NoticeThemeTokens.spaceMd),
                decoration: BoxDecoration(
                  color: colors.readCardBg,
                  borderRadius: BorderRadius.circular(
                    NoticeThemeTokens.iconTileRadius,
                  ),
                  border: Border.all(color: colors.readBorder),
                ),
                child: SelectableText(
                  url,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.brandPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: NoticeThemeTokens.spaceLg),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      child: Text('close'.tr()),
                    ),
                  ),
                  const SizedBox(width: NoticeThemeTokens.spaceMd),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.brandPrimary,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: url));
                        if (!sheetContext.mounted) return;
                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(content: Text('attachment_copied'.tr())),
                          );
                      },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: Text('attachment_copy'.tr()),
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
