import 'package:flutter/material.dart';
import '../models/child_profile_model.dart';
import '../theme/app_theme.dart';

/// Avatar visual para perfiles infantiles basado en [ChildAvatarCatalog].
class ChildAvatarWidget extends StatelessWidget {
  final String avatarId;
  final double radius;
  final bool isSelected;

  const ChildAvatarWidget({
    super.key,
    required this.avatarId,
    this.radius = 26,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final option = ChildAvatarCatalog.byId(avatarId);

    return Container(
      padding: EdgeInsets.all(isSelected ? 3 : 0),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: isSelected
            ? Border.all(color: HappyBeeColors.happyBlue, width: 2.5)
            : null,
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: option.backgroundColor,
        child: Icon(
          option.icon,
          size: radius * 1.05,
          color: option.iconColor,
        ),
      ),
    );
  }
}
