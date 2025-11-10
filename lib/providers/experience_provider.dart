import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../models/experience.dart';
import '../services/api services.dart';


final apiServiceProvider = Provider((ref) => ApiService());

final experiencesProvider = FutureProvider<List<Experience>>((ref) async {
  return ref.watch(apiServiceProvider).getExperiences();
});

final selectedExperienceIdsProvider = StateProvider<Set<int>>((ref) => {});
final experienceTextProvider = StateProvider<String>((ref) => '');

// Add these providers
final questionTextProvider = StateProvider<String>((ref) => '');
final audioPathProvider = StateProvider<String?>((ref) => null);
final videoPathProvider = StateProvider<String?>((ref) => null);
final isAudioRecordingProvider = StateProvider<bool>((ref) => false);