import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/domain/notice.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({
    super.key,
    required this.notice,
    required this.isExpanded,
    required this.isSaving,
    required this.onTap,
    required this.onSwipeToggle,
    required this.onAttachmentTap,
  });

  final Notice notice;
  final bool isExpanded;
  final bool isSaving;
  final VoidCallback onTap;
  final VoidCallback onSwipeToggle;
  final VoidCallback onAttachmentTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.noticeColors;
    final locale = context.locale;
    final isUnread = !notice.isRead;

    return Padding(
      padding: const EdgeInsets.only(bottom: NoticeThemeTokens.spaceMd),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(NoticeThemeTokens.cardRadius),
        child: Dismissible(
          key: ValueKey('dismiss_${notice.id}'),
          direction: DismissDirection.horizontal,
          confirmDismiss: (_) async {
            onSwipeToggle();
            return false;
          },
          background: _SwipeBackground(
            alignment: Alignment.centerLeft,
            isUnread: isUnread,
            colors: colors,
          ),
          secondaryBackground: _SwipeBackground(
            alignment: Alignment.centerRight,
            isUnread: isUnread,
            colors: colors,
          ),
          child: Semantics(
            button: true,
            label:
                '${isUnread ? 'a11y_unread_notice'.tr() : 'a11y_read_notice'.tr()}: ${notice.localizedTitle(locale)}',
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              decoration: BoxDecoration(
                color: isUnread ? colors.unreadCardBg : colors.readCardBg,
                borderRadius: BorderRadius.circular(
                  NoticeThemeTokens.cardRadius,
                ),
                border: Border.all(
                  color: isUnread ? colors.unreadBorder : colors.readBorder,
                  width: isUnread ? 1.2 : 1.0,
                ),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(
                  NoticeThemeTokens.cardRadius,
                ),
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.all(NoticeThemeTokens.spaceLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          _CategoryIconTile(
                            category: notice.category,
                            isUnread: isUnread,
                            colors: colors,
                          ),
                          const SizedBox(width: NoticeThemeTokens.spaceMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (isUnread) ...[
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          top: 7,
                                          right: 6,
                                        ),
                                        child: Container(
                                          width: 7,
                                          height: 7,
                                          decoration: BoxDecoration(
                                            color: colors.brandPrimary,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ),
                                    ],
                                    Expanded(
                                      child: Text(
                                        notice.localizedTitle(locale),
                                        style: TextStyle(
                                          fontSize: 15.5,
                                          height: 1.25,
                                          fontWeight: isUnread
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: isUnread
                                              ? colors.unreadInk
                                              : colors.readInk,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${_formatPublishedAt(notice.publishedAt)} · ${_categoryLabel(notice.category)}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: colors.mutedInk,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isUnread) ...[
                            const SizedBox(width: NoticeThemeTokens.spaceSm),
                            Text(
                              'badge_new'.tr(),
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: colors.brandPrimary,
                              ),
                            ),
                          ] else if (isSaving) ...[
                            const SizedBox(width: NoticeThemeTokens.spaceSm),
                            SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: colors.brandPrimary,
                              ),
                            ),
                          ],
                        ],
                      ),
                      AnimatedCrossFade(
                        firstChild: const SizedBox.shrink(),
                        secondChild: Padding(
                          padding: const EdgeInsets.only(
                            top: NoticeThemeTokens.spaceMd,
                            left: 56,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Divider(
                                height: 1,
                                color: isUnread
                                    ? colors.unreadBorder
                                    : colors.readBorder,
                              ),
                              const SizedBox(height: NoticeThemeTokens.spaceMd),
                              Text(
                                notice.localizedBody(locale),
                                style: TextStyle(
                                  fontSize: 14.5,
                                  height: 1.5,
                                  color: colors.unreadInk,
                                ),
                              ),
                              if (notice.hasAttachment) ...[
                                const SizedBox(
                                  height: NoticeThemeTokens.spaceMd,
                                ),
                                ActionChip(
                                  avatar: Icon(
                                    Icons.attach_file_rounded,
                                    size: 16,
                                    color: colors.brandPrimary,
                                  ),
                                  label: Text(
                                    notice.localizedAttachmentLabel(locale) ??
                                        '',
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: colors.brandPrimary,
                                    ),
                                  ),
                                  backgroundColor: colors.iconTileBg,
                                  side: BorderSide(color: colors.unreadBorder),
                                  onPressed: onAttachmentTap,
                                ),
                              ],
                            ],
                          ),
                        ),
                        crossFadeState: isExpanded
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        duration: const Duration(milliseconds: 220),
                        sizeCurve: Curves.easeOutCubic,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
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

  String _formatPublishedAt(String raw) {
    final parts = raw.split(':');
    if (parts.length < 2) return raw;
    final hour24 = int.tryParse(parts[0]);
    final minute = parts[1].padLeft(2, '0');
    if (hour24 == null) return raw;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    return '$hour12:$minute $period';
  }
}

class _CategoryIconTile extends StatelessWidget {
  const _CategoryIconTile({
    required this.category,
    required this.isUnread,
    required this.colors,
  });

  final NoticeCategory category;
  final bool isUnread;
  final NoticeThemeTokens colors;

  @override
  Widget build(BuildContext context) {
    final iconData = switch (category) {
      NoticeCategory.exams => Icons.campaign_rounded,
      NoticeCategory.classes => Icons.videocam_rounded,
      NoticeCategory.general => Icons.description_outlined,
    };

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: isUnread ? colors.iconTileBg : colors.readIconTileBg,
        borderRadius: BorderRadius.circular(NoticeThemeTokens.iconTileRadius),
      ),
      child: Icon(
        iconData,
        size: 22,
        color: isUnread ? colors.iconTileFg : colors.readIconTileFg,
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.alignment,
    required this.isUnread,
    required this.colors,
  });

  final Alignment alignment;
  final bool isUnread;
  final NoticeThemeTokens colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(
        horizontal: NoticeThemeTokens.spaceLg,
      ),
      decoration: BoxDecoration(
        color: colors.iconTileBg,
        borderRadius: BorderRadius.circular(NoticeThemeTokens.cardRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isUnread
                ? Icons.mark_email_read_outlined
                : Icons.mark_email_unread_outlined,
            size: 20,
            color: colors.brandPrimary,
          ),
          const SizedBox(width: NoticeThemeTokens.spaceSm),
          Text(
            isUnread ? 'swipe_mark_read'.tr() : 'swipe_mark_unread'.tr(),
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: colors.brandPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
