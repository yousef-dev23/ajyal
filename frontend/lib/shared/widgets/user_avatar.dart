import 'package:flutter/material.dart';

import '../../core/extensions/string_ext.dart';

/// Circular avatar: network image when available, otherwise initials.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.radius = 18,
  });

  final String name;
  final String? imageUrl;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasImage = imageUrl != null && imageUrl!.isNotEmpty;
    return CircleAvatar(
      radius: radius,
      backgroundColor: scheme.primaryContainer,
      foregroundColor: scheme.onPrimaryContainer,
      foregroundImage: hasImage ? NetworkImage(imageUrl!) : null,
      onForegroundImageError: hasImage ? (_, _) {} : null,
      child: Text(
        name.initials,
        style: TextStyle(fontSize: radius * 0.75, fontWeight: FontWeight.w700),
      ),
    );
  }
}
