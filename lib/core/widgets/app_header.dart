import 'bksda_logo.dart';
import 'package:flutter/material.dart';
import '../storage/auth_storage.dart';
import '../theme/app_colors.dart';

class AppHeader extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onNotificationTap;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onProfileTap;
  final int unreadNotifications;

  const AppHeader({
    super.key,
    this.onNotificationTap,
    this.onSettingsTap,
    this.onProfileTap,
    this.unreadNotifications = 0,
  });

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final user = AuthStorage.currentUser;

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      toolbarHeight: 68,
      titleSpacing: 16,
      title: Row(
        children: [
          // Logo resmi BKSDA
          const BksdaLogo(size: 40),
          const SizedBox(width: 10),
          // App Title
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'E-OFFICE',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryBlue,
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: 1),
              Text(
                'SKSDA WILAYAH II PEMALANG',
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textGrey,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        // Notification Bell
        IconButton(
          tooltip: 'Notifikasi',
          onPressed: onNotificationTap,
          icon: Badge(
            isLabelVisible: unreadNotifications > 0,
            backgroundColor: AppColors.red,
            label: Text(
              unreadNotifications > 99 ? '99+' : '$unreadNotifications',
              style: const TextStyle(fontSize: 10, color: Colors.white),
            ),
            child: const Icon(
              Icons.notifications_outlined,
              color: AppColors.textDark,
              size: 23,
            ),
          ),
        ),
        // Settings Gear
        IconButton(
          tooltip: 'Pengaturan',
          onPressed: onSettingsTap,
          icon: const Icon(
            Icons.settings_outlined,
            color: AppColors.textDark,
            size: 22,
          ),
        ),
        // User Avatar with Online Dot
        Padding(
          padding: const EdgeInsets.only(right: 16, left: 4),
          child: GestureDetector(
            onTap: onProfileTap,
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: AppColors.blueLight,
                  child: Text(
                    user != null && user.name.isNotEmpty
                        ? user.name
                              .trim()
                              .split(' ')
                              .map((e) => e.isNotEmpty ? e[0] : '')
                              .take(2)
                              .join()
                              .toUpperCase()
                        : 'ST',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: AppColors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
