import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

class PlayerCover extends StatelessWidget {
  final String? coverUrl;
  final double? maxWidth;
  final bool isPlaying;
  
  const PlayerCover({
    super.key,
    this.coverUrl,
    this.maxWidth = 480,
    this.isPlaying = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: AnimatedScale(
        scale: isPlaying ? 1.0 : 0.92,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          constraints: BoxConstraints(
            maxWidth: maxWidth ?? 480,
          ),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: colorScheme.primary.withOpacity(isPlaying ? 0.24 : 0.12),
                blurRadius: isPlaying ? 32 : 20,
                spreadRadius: isPlaying ? 2 : 0,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: coverUrl != null && coverUrl!.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: coverUrl!,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Shimmer.fromColors(
                      baseColor: colorScheme.surfaceContainerHighest,
                      highlightColor: colorScheme.surface,
                      child: ColoredBox(color: colorScheme.surface),
                    ),
                    errorWidget: (context, url, error) => ColoredBox(
                      color: colorScheme.errorContainer,
                      child: Center(
                        child: Icon(
                          Icons.error_outline,
                          size: 48,
                          color: colorScheme.error,
                        ),
                      ),
                    ),
                  )
                : ColoredBox(
                    color: colorScheme.primaryContainer,
                    child: Center(
                      child: Icon(
                        Icons.music_note,
                        size: 100,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
} 
