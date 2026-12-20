import 'package:cached_network_image/cached_network_image.dart';
import 'package:contacts_manager_app/core/resources/app_colors.dart';
import 'package:flutter/material.dart';

/// Circular avatar: the cached network image, or the contact's initials when
/// there is no image (or it cannot be loaded, e.g. offline for the first time).
class ContactAvatar extends StatelessWidget {
  final String? imageUrl;
  final String initials;
  final double size;

  const ContactAvatar({
    super.key,
    required this.imageUrl,
    required this.initials,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final fallback = _InitialsAvatar(initials: initials, size: size);

    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: (url == null || url.isEmpty)
            ? fallback
            : CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (context, _) => fallback,
                errorWidget: (context, _, error) => fallback,
              ),
      ),
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  final String initials;
  final double size;

  const _InitialsAvatar({required this.initials, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: AppColors.of(context).primaryLightColor,
      child: initials.isEmpty
          ? Icon(
              Icons.person_rounded,
              size: 0.5 * size,
              color: AppColors.of(context).primaryColor,
            )
          : Text(
              initials,
              maxLines: 1,
              style: Theme.of(context).textTheme.labelLarge,
            ),
    );
  }
}
