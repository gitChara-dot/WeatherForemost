import 'package:flutter/material.dart';

/// Empty-state view displayed when the user has not added any cities yet.
class NoDataFoundWidget extends StatelessWidget {
  const NoDataFoundWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bgColor = theme.scaffoldBackgroundColor;
    final mutedIconColor = colorScheme.outline;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 96,
              height: 84,
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 10,
                    child: Icon(
                      Icons.wb_sunny_outlined,
                      size: 44,
                      color: mutedIconColor,
                    ),
                  ),

                  Positioned(
                    top: 12,
                    left: 18,
                    child: Icon(Icons.wb_cloudy, size: 50, color: bgColor),
                  ),

                  Positioned(
                    top: 12,
                    left: 18,
                    child: Icon(
                      Icons.wb_cloudy_outlined,
                      size: 50,
                      color: mutedIconColor,
                    ),
                  ),
                  Positioned(
                    top: 33,
                    left: 43,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: bgColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 19,
                    left: 28,
                    child: Icon(
                      Icons.search_rounded,
                      size: 70,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No data Found',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Please add a city to track its weather',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.outline,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
