import 'package:material_ui/material_ui.dart';

import 'package:klankie/core/theme/style.dart';

// Een plaatje uit de map assets/images.
// Ontbreekt het plaatje, dan tonen we een lichte plaatshouder.
class AppImage extends StatelessWidget {
  final String path;
  final double radius;

  const AppImage({super.key, required this.path, this.radius = 24});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stack) => const _Placeholder(),
      ),
    );
  }
}

// Lichte plaatshouder als het plaatje ontbreekt.
class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.orangeLight,
      child: const Center(
        child: Icon(Icons.image_outlined, color: AppColors.orange, size: 48),
      ),
    );
  }
}
