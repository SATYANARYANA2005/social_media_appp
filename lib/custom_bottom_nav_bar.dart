import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../app_constant.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppConstant.PADDING_MEDIUM),
      height: 70,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withOpacity(0.8),
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_XL),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_XL),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppConstant.PADDING_SMALL),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(context, icon: Icons.home_rounded, index: 0),
                _buildNavItem(context, icon: Icons.search_rounded, index: 1),
                _buildNavItem(context, icon: Icons.add_box_rounded, index: 2, isCenter: true),
                _buildNavItem(context, icon: Icons.notifications_rounded, index: 3),
                _buildNavItem(context, icon: Icons.person_rounded, index: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, {required IconData icon, required int index, bool isCenter = false}) {
    final bool isSelected = currentIndex == index;

    if (isCenter) {
      return GestureDetector(
        onTap: () => onTap(index),
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            gradient: AppConstant.BUTTON_GRADIENT,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppConstant.PRIMARY_COLOR.withOpacity(0.5),
                blurRadius: 10,
                spreadRadius: 2,
              )
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 30),
        ).animate(target: isSelected ? 1 : 0).scale(
              duration: 200.ms,
              begin: const Offset(1, 1),
              end: const Offset(1.1, 1.1),
            ),
      );
    }

    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: 300.ms,
              curve: Curves.elasticOut,
              transform: Matrix4.translationValues(0, isSelected ? -5 : 0, 0),
              child: Icon(
                icon,
                color: isSelected ? AppConstant.PRIMARY_COLOR : AppConstant.TEXT_SECONDARY,
                size: 28,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: 200.ms,
              height: 4,
              width: isSelected ? 20 : 0,
              decoration: BoxDecoration(
                color: AppConstant.PRIMARY_COLOR,
                borderRadius: BorderRadius.circular(AppConstant.BORDER_RADIUS_FULL),
              ),
            ),
          ],
        ),
      ),
    );
  }
}