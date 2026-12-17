import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:khao_sat_nha_tro/shared/constants/app_colors.dart';
import 'package:khao_sat_nha_tro/shared/constants/storage_constants.dart';

class FigmaBottomNav extends StatelessWidget {
  final int currentIndex; // -1 means none highlighted (e.g. during survey steps)
  final ValueChanged<int> onTap;
  final int draftBadgeCount;
  final int pendingSyncCount;

  const FigmaBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.draftBadgeCount = 0,
    this.pendingSyncCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(
          top: BorderSide(color: AppColors.divider, width: 1),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              _NavItem(
                label: 'Trang chủ',
                isActive: currentIndex == 0,
                activeIconPath: AppAssets.navHomeActive,
                inactiveIconPath: AppAssets.navHome,
                onTap: () => onTap(0),
              ),
              _NavItem(
                label: 'Bản nháp',
                isActive: currentIndex == 1,
                activeIconPath: AppAssets.navDraftActive,
                inactiveIconPath: AppAssets.navDraft,
                badgeCount: draftBadgeCount,
                onTap: () => onTap(1),
              ),
              _NavItem(
                label: 'Đã gửi',
                isActive: currentIndex == 2,
                activeIconPath: AppAssets.navSentActive,
                inactiveIconPath: AppAssets.navSent,
                badgeCount: pendingSyncCount,
                badgeColor: AppColors.warning,
                onTap: () => onTap(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final bool isActive;
  final String activeIconPath;
  final String inactiveIconPath;
  final int badgeCount;
  final Color? badgeColor;
  final VoidCallback onTap;

  const _NavItem({
    required this.label,
    required this.isActive,
    required this.activeIconPath,
    required this.inactiveIconPath,
    required this.onTap,
    this.badgeCount = 0,
    this.badgeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 68,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primaryLight : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  SvgPicture.asset(
                    isActive ? activeIconPath : inactiveIconPath,
                    width: 26,
                    height: 26,
                  ),
                  if (badgeCount > 0)
                    Positioned(
                      right: -10,
                      top: -5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                        decoration: BoxDecoration(
                          color: badgeColor ?? AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          badgeCount > 99 ? '99+' : '$badgeCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                  color: isActive ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
