import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/core/theme/app_theme.dart';

class NoticesSkeletonList extends StatefulWidget {
  const NoticesSkeletonList({super.key});

  @override
  State<NoticesSkeletonList> createState() => _NoticesSkeletonListState();
}

class _NoticesSkeletonListState extends State<NoticesSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.noticeColors;

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final barColor = Color.lerp(
          colors.skeletonBase,
          colors.skeletonHighlight,
          _controller.value,
        )!;

        return ListView.builder(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            NoticeThemeTokens.spaceLg,
            NoticeThemeTokens.spaceSm,
            NoticeThemeTokens.spaceLg,
            NoticeThemeTokens.spaceXl,
          ),
          itemCount: 5,
          itemBuilder: (context, index) {
            return Container(
              margin: const EdgeInsets.only(bottom: NoticeThemeTokens.spaceMd),
              padding: const EdgeInsets.all(NoticeThemeTokens.spaceLg),
              decoration: BoxDecoration(
                color: colors.unreadCardBg,
                borderRadius: BorderRadius.circular(
                  NoticeThemeTokens.cardRadius,
                ),
                border: Border.all(color: colors.readBorder),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: BorderRadius.circular(
                        NoticeThemeTokens.iconTileRadius,
                      ),
                    ),
                  ),
                  const SizedBox(width: NoticeThemeTokens.spaceMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 14,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: barColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 10),
                        FractionallySizedBox(
                          widthFactor: 0.62,
                          child: Container(
                            height: 12,
                            decoration: BoxDecoration(
                              color: barColor,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class NoticesEmptyView extends StatelessWidget {
  const NoticesEmptyView({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.noticeColors;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: NoticeThemeTokens.spaceXl,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: colors.iconTileBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, size: 34, color: colors.brandPrimary),
                    ),
                    const SizedBox(height: NoticeThemeTokens.spaceLg),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: colors.unreadInk,
                      ),
                    ),
                    const SizedBox(height: NoticeThemeTokens.spaceSm),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: colors.mutedInk,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class NoticesErrorView extends StatelessWidget {
  const NoticesErrorView({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.noticeColors;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: NoticeThemeTokens.spaceXl,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: colors.errorSoftBg,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        size: 36,
                        color: colors.errorInk,
                      ),
                    ),
                    const SizedBox(height: NoticeThemeTokens.spaceLg),
                    Text(
                      'error_title'.tr(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: colors.unreadInk,
                      ),
                    ),
                    const SizedBox(height: NoticeThemeTokens.spaceSm),
                    Text(
                      'error_subtitle'.tr(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.45,
                        color: colors.mutedInk,
                      ),
                    ),
                    const SizedBox(height: NoticeThemeTokens.spaceLg),
                    FilledButton(
                      onPressed: onRetry,
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.brandPrimary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: NoticeThemeTokens.spaceXl,
                          vertical: NoticeThemeTokens.spaceMd,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            NoticeThemeTokens.chipRadius,
                          ),
                        ),
                      ),
                      child: Text(
                        'retry'.tr(),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
