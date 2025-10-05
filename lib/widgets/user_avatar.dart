import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../constants/colors.dart';

class UserAvatar extends StatelessWidget {
  final String imageUrl;
  final double size;
  final bool isOnline;
  final bool showStatus;

  const UserAvatar({
    Key? key,
    required this.imageUrl,
    this.size = 50,
    this.isOnline = false,
    this.showStatus = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primary.withOpacity(0.5),
              width: 2,
            ),
          ),
          child: ClipOval(
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: AppColors.card,
                child: Icon(
                  Icons.person,
                  color: AppColors.textSecondary,
                  size: size * 0.6,
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: AppColors.card,
                child: Icon(
                  Icons.person,
                  color: AppColors.textSecondary,
                  size: size * 0.6,
                ),
              ),
            ),
          ),
        ),
        if (showStatus && isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: size * 0.25,
              height: size * 0.25,
              decoration: BoxDecoration(
                color: AppColors.online,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.background,
                  width: 2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}