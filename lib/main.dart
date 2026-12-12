import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app.dart';
import 'services/practice_cues.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  initPlatform();
  runApp(const ProviderScope(child: WorkoutApp()));
}
