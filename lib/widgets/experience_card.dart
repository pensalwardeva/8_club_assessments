
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constant/constants.dart';
import '../models/experience.dart';
import '../providers/experience_provider.dart';



class ExperienceCard extends ConsumerWidget {
  final Experience experience;
  final bool isSelected;

  const ExperienceCard({
    super.key,
    required this.experience,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        final currentSelected = ref.read(selectedExperienceIdsProvider);
        final newSelected = Set<int>.from(currentSelected);
        if (newSelected.contains(experience.id)) {
          newSelected.remove(experience.id);
        } else {
          newSelected.add(experience.id);
        }
        ref.read(selectedExperienceIdsProvider.notifier).state = newSelected;
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 112,
        height: 112,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: DecorationImage(
            image: NetworkImage(experience.imageUrl),
            fit: BoxFit.cover,
            colorFilter: isSelected
                ? null
                : const ColorFilter.matrix([
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0, 0, 0, 1, 0,
            ]),
          ),
          border: isSelected ? Border.all(color: AppColors.primary, width: 2) : null,
        ),
        child: Stack(
          children: [
            if (isSelected)
              const Positioned(
                top: 8,
                right: 8,
                child: Icon(Icons.check_circle, color: Colors.white, size: 20),
              ),
            Positioned(
              bottom: 8,
              left: 8,
              right: 8,
              child: Text(
                experience.name,
                style: AppTextStyles.bodyRegular.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}