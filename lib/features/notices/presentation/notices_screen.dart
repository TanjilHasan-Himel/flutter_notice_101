import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/core/theme/theme_mode_provider.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_filter.dart';
import 'package:notice_101/features/notices/presentation/notices_controller.dart';
import 'package:notice_101/features/notices/presentation/widgets/attachment_preview_sheet.dart';
import 'package:notice_101/features/notices/presentation/widgets/debug_options_sheet.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_card.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_states.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncBoard = ref.watch(noticesControllerProvider);
    final controller = ref.read(noticesControllerProvider.notifier);
    final themeMode = ref.watch(appThemeModeProvider);
    final colors = context.noticeColors;

    ref.listen<AsyncValue<NoticesBoardState>>(noticesControllerProvider, (
      previous,
      next,
    ) {
      final prevSeq = previous?.value?.feedback?.seq;
      final event = next.value?.feedback;
      if (event == null || event.seq == prevSeq) return;
      _showFeedbackSnackBar(context, controller, event);
    });

    final boardState = asyncBoard.value;
    final canMarkAll =
        boardState != null && boardState.hasUnread && !boardState.isMarkingAll;

    return Scaffold(
      appBar: AppBar(
        title: Text('app_title'.tr()),
        actions: [
          if (boardState != null)
            TextButton(
              onPressed: canMarkAll ? controller.markAllAsRead : null,
              style: TextButton.styleFrom(
                foregroundColor: colors.brandPrimary,
                disabledForegroundColor: colors.mutedInk.withValues(
                  alpha: 0.45,
                ),
              ),
              child: Text(
                'mark_all_read'.tr(),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          PopupMenuButton<String>(
            tooltip: 'a11y_more_options'.tr(),
            icon: Icon(Icons.more_vert, color: colors.unreadInk),
            onSelected: (value) async {
              switch (value) {
                case 'lang':
                  final nextLocale = context.locale.languageCode == 'en'
                      ? const Locale('bn')
                      : const Locale('en');
                  await context.setLocale(nextLocale);
                case 'theme':
                  ref.read(appThemeModeProvider.notifier).toggle();
                case 'debug':
                  await showDebugOptionsSheet(context);
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'lang',
                child: Row(
                  children: [
                    const Icon(Icons.translate_rounded, size: 20),
                    const SizedBox(width: 12),
                    Flexible(child: Text('menu_language'.tr())),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'theme',
                child: Row(
                  children: [
                    Icon(
                      themeMode == ThemeMode.dark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        themeMode == ThemeMode.dark
                            ? 'menu_theme_light'.tr()
                            : 'menu_theme_dark'.tr(),
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'debug',
                child: Row(
                  children: [
                    const Icon(Icons.tune_rounded, size: 20),
                    const SizedBox(width: 12),
                    Flexible(child: Text('menu_debug'.tr())),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (boardState != null)
            _FilterChipBar(
              filter: boardState.filter,
              unreadCount: boardState.unreadCount,
              onSelectStatus: controller.setStatusFilter,
              onToggleCategory: controller.setCategoryFilter,
            ),
          Expanded(
            child: asyncBoard.when(
              skipLoadingOnReload: true,
              loading: () => const NoticesSkeletonList(),
              error: (_, _) => RefreshIndicator(
                color: colors.brandPrimary,
                onRefresh: controller.refresh,
                child: NoticesErrorView(onRetry: controller.refresh),
              ),
              data: (state) {
                final visible = state.visibleNotices;
                return RefreshIndicator(
                  color: colors.brandPrimary,
                  onRefresh: controller.refresh,
                  child: visible.isEmpty
                      ? _buildEmptyState(state)
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(
                            NoticeThemeTokens.spaceLg,
                            NoticeThemeTokens.spaceSm,
                            NoticeThemeTokens.spaceLg,
                            NoticeThemeTokens.spaceXl,
                          ),
                          itemCount: visible.length,
                          itemBuilder: (context, index) {
                            final notice = visible[index];
                            return NoticeCard(
                              notice: notice,
                              isExpanded: state.expandedIds.contains(notice.id),
                              isSaving: state.inFlightIds.contains(notice.id),
                              onTap: () =>
                                  controller.openOrToggleNotice(notice.id),
                              onSwipeToggle: () =>
                                  controller.toggleReadViaSwipe(notice.id),
                              onAttachmentTap: () {
                                final url = notice.attachmentUrl;
                                final label = notice.localizedAttachmentLabel(
                                  context.locale,
                                );
                                if (url == null || label == null) return;
                                showAttachmentPreviewSheet(
                                  context,
                                  label: label,
                                  url: url,
                                );
                              },
                            );
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(NoticesBoardState state) {
    if (state.notices.isEmpty) {
      return NoticesEmptyView(
        icon: Icons.campaign_rounded,
        title: 'empty_title'.tr(),
        subtitle: 'empty_subtitle'.tr(),
      );
    }

    if (state.filter.status == NoticeStatusFilter.unread &&
        state.unreadCount == 0) {
      return NoticesEmptyView(
        icon: Icons.mark_email_read_outlined,
        title: 'empty_unread_title'.tr(),
        subtitle: 'empty_unread_subtitle'.tr(),
      );
    }

    return NoticesEmptyView(
      icon: Icons.filter_list_off_rounded,
      title: 'empty_filtered_title'.tr(),
      subtitle: 'empty_filtered_subtitle'.tr(),
    );
  }

  void _showFeedbackSnackBar(
    BuildContext context,
    NoticesController controller,
    NoticeFeedbackEvent event,
  ) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();

    final SnackBar snackBar = switch (event.type) {
      NoticeFeedbackType.saveReadFailed => SnackBar(
        content: Text('save_failed_read'.tr()),
        action: event.noticeId == null
            ? null
            : SnackBarAction(
                label: 'snackbar_retry'.tr(),
                onPressed: () => controller.retryMarkAsRead(event.noticeId!),
              ),
      ),
      NoticeFeedbackType.saveUnreadFailed => SnackBar(
        content: Text('save_failed_update'.tr()),
        action: event.noticeId == null
            ? null
            : SnackBarAction(
                label: 'snackbar_retry'.tr(),
                onPressed: () => controller.retryMarkAsUnread(event.noticeId!),
              ),
      ),
      NoticeFeedbackType.markAllFailed => SnackBar(
        content: Text('save_failed_mark_all'.tr()),
        action: SnackBarAction(
          label: 'snackbar_retry'.tr(),
          onPressed: controller.markAllAsRead,
        ),
      ),
      NoticeFeedbackType.markedReadWithUndo => SnackBar(
        content: Text('marked_as_read'.tr()),
        action: event.noticeId == null
            ? null
            : SnackBarAction(
                label: 'snackbar_undo'.tr(),
                onPressed: () => controller.undoLastReadToggle(
                  event.noticeId!,
                  restoreRead: false,
                ),
              ),
      ),
      NoticeFeedbackType.markedUnreadWithUndo => SnackBar(
        content: Text('marked_as_unread'.tr()),
        action: event.noticeId == null
            ? null
            : SnackBarAction(
                label: 'snackbar_undo'.tr(),
                onPressed: () => controller.undoLastReadToggle(
                  event.noticeId!,
                  restoreRead: true,
                ),
              ),
      ),
      NoticeFeedbackType.markedAllSuccess => SnackBar(
        content: Text('marked_all_read'.tr()),
      ),
    };

    messenger.showSnackBar(snackBar);
  }
}

class _FilterChipBar extends StatefulWidget {
  const _FilterChipBar({
    required this.filter,
    required this.unreadCount,
    required this.onSelectStatus,
    required this.onToggleCategory,
  });

  final NoticeFilter filter;
  final int unreadCount;
  final ValueChanged<NoticeStatusFilter> onSelectStatus;
  final ValueChanged<NoticeCategory?> onToggleCategory;

  @override
  State<_FilterChipBar> createState() => _FilterChipBarState();
}

class _FilterChipBarState extends State<_FilterChipBar> {
  bool _showCategories = false;

  @override
  Widget build(BuildContext context) {
    final filter = widget.filter;
    final colors = context.noticeColors;
    final hasCategory = filter.category != null;
    final iconActive = _showCategories || hasCategory;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        NoticeThemeTokens.spaceLg,
        NoticeThemeTokens.spaceXs,
        NoticeThemeTokens.spaceLg,
        NoticeThemeTokens.spaceSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _FilterPill(
                label: 'filter_all'.tr(),
                selected:
                    filter.status == NoticeStatusFilter.all && !hasCategory,
                onTap: () {
                  widget.onSelectStatus(NoticeStatusFilter.all);
                  if (filter.category != null) {
                    widget.onToggleCategory(filter.category);
                  }
                },
              ),
              const SizedBox(width: NoticeThemeTokens.spaceSm),
              _FilterPill(
                label: 'filter_unread'.tr(),
                badgeCount: widget.unreadCount,
                selected: filter.status == NoticeStatusFilter.unread,
                onTap: () => widget.onSelectStatus(
                  filter.status == NoticeStatusFilter.unread
                      ? NoticeStatusFilter.all
                      : NoticeStatusFilter.unread,
                ),
              ),
              const SizedBox(width: NoticeThemeTokens.spaceSm),
              Tooltip(
                message: 'a11y_filter_topics'.tr(),
                child: Material(
                  color: iconActive ? colors.iconTileBg : colors.unreadCardBg,
                  borderRadius: BorderRadius.circular(
                    NoticeThemeTokens.chipRadius,
                  ),
                  child: InkWell(
                    onTap: () =>
                        setState(() => _showCategories = !_showCategories),
                    borderRadius: BorderRadius.circular(
                      NoticeThemeTokens.chipRadius,
                    ),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: NoticeThemeTokens.spaceMd,
                        vertical: NoticeThemeTokens.spaceSm,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          NoticeThemeTokens.chipRadius,
                        ),
                        border: Border.all(
                          color: iconActive
                              ? colors.brandPrimary
                              : colors.readBorder,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.filter_list_rounded,
                            size: 18,
                            color: iconActive
                                ? colors.brandPrimary
                                : colors.unreadInk,
                          ),
                          if (hasCategory && !_showCategories) ...[
                            const SizedBox(width: 6),
                            Text(
                              _categoryLabel(filter.category!),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: colors.brandPrimary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topLeft,
            child: _showCategories
                ? Padding(
                    padding: const EdgeInsets.only(
                      top: NoticeThemeTokens.spaceSm,
                    ),
                    child: Wrap(
                      spacing: NoticeThemeTokens.spaceSm,
                      runSpacing: NoticeThemeTokens.spaceSm,
                      children: [
                        _FilterPill(
                          label: 'category_exams'.tr(),
                          selected: filter.category == NoticeCategory.exams,
                          onTap: () =>
                              widget.onToggleCategory(NoticeCategory.exams),
                        ),
                        _FilterPill(
                          label: 'category_classes'.tr(),
                          selected: filter.category == NoticeCategory.classes,
                          onTap: () =>
                              widget.onToggleCategory(NoticeCategory.classes),
                        ),
                        _FilterPill(
                          label: 'category_general'.tr(),
                          selected: filter.category == NoticeCategory.general,
                          onTap: () =>
                              widget.onToggleCategory(NoticeCategory.general),
                        ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  String _categoryLabel(NoticeCategory category) {
    return switch (category) {
      NoticeCategory.exams => 'category_exams'.tr(),
      NoticeCategory.classes => 'category_classes'.tr(),
      NoticeCategory.general => 'category_general'.tr(),
    };
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.badgeCount,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int? badgeCount;

  @override
  Widget build(BuildContext context) {
    final colors = context.noticeColors;

    return Material(
      color: selected ? colors.brandPrimary : colors.unreadCardBg,
      borderRadius: BorderRadius.circular(NoticeThemeTokens.chipRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(NoticeThemeTokens.chipRadius),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: NoticeThemeTokens.spaceMd + 2,
            vertical: NoticeThemeTokens.spaceSm,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(NoticeThemeTokens.chipRadius),
            border: Border.all(
              color: selected ? colors.brandPrimary : colors.readBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : colors.unreadInk,
                ),
              ),
              if (badgeCount != null) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.22)
                        : colors.iconTileBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : colors.brandPrimary,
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
