import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class AppBottomBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const AppBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildItem(0, 'Beranda', Icons.home_outlined, Icons.home),
              _buildItem(
                1,
                'Tugas',
                Icons.assignment_outlined,
                Icons.assignment,
              ),
              _buildItem(
                2,
                'Dokumen',
                Icons.description_outlined,
                Icons.description,
              ),
              _buildItem(3, 'Surat', Icons.mail_outline, Icons.mail),
              _buildItem(
                4,
                'Disposisi',
                Icons.create_new_folder_outlined,
                Icons.create_new_folder,
              ),
              _buildItem(
                5,
                'Arsip',
                Icons.inventory_2_outlined,
                Icons.inventory_2,
              ),
              _buildItem(6, 'Profil', Icons.person_outline, Icons.person),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildItem(
    int index,
    String label,
    IconData icon,
    IconData activeIcon,
  ) {
    final isSelected = currentIndex == index;

    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: isSelected ? AppColors.primaryBlue : AppColors.textGrey,
              size: 22,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.primaryBlue : AppColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
