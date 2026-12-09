import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/domain/notice_debug_state.dart';
import 'package:notice_101/features/notices/presentation/notices_controller.dart';

Future<void> showDebugOptionsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _DebugOptionsSheet(),
  );
}

class _DebugOptionsSheet extends ConsumerWidget {
  const _DebugOptionsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debugState = ref.watch(noticeDebugProvider);
    final debugController = ref.read(noticeDebugProvider.notifier);
    final colors = context.noticeColors;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          NoticeThemeTokens.spaceLg,
          0,
          NoticeThemeTokens.spaceLg,
          NoticeThemeTokens.spaceLg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'debug_title'.tr(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: colors.unreadInk,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'debug_subtitle'.tr(),
              style: TextStyle(fontSize: 13, color: colors.mutedInk),
            ),
            const SizedBox(height: NoticeThemeTokens.spaceSm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: colors.brandPrimary,
              title: Text('debug_fail_load'.tr()),
              subtitle: Text('debug_fail_load_desc'.tr()),
              value: debugState.failNextLoadOnce,
              onChanged: debugController.setFailNextLoadOnce,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: colors.brandPrimary,
              title: Text('debug_fail_save'.tr()),
              subtitle: Text('debug_fail_save_desc'.tr()),
              value: debugState.failNextSaveOnce,
              onChanged: debugController.setFailNextSaveOnce,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeThumbColor: colors.brandPrimary,
              title: Text('debug_empty_once'.tr()),
              subtitle: Text('debug_empty_once_desc'.tr()),
              value: debugState.simulateEmptyOnce,
              onChanged: debugController.setSimulateEmptyOnce,
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.restart_alt_rounded, color: colors.errorInk),
              title: Text(
                'debug_reset_reads'.tr(),
                style: TextStyle(
                  color: colors.errorInk,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text('debug_reset_reads_desc'.tr()),
              onTap: () {
                Navigator.of(context).pop();
                ref.read(noticesControllerProvider.notifier).resetReadState();
              },
            ),
          ],
        ),
      ),
    );
  }
}
