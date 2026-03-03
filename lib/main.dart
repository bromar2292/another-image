import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;

import 'core/theme/app_theme.dart';
import 'features/image_viewer/data/repositories/image_repository.dart';
import 'features/image_viewer/presentation/cubit/image_cubit.dart';
import 'features/image_viewer/presentation/screens/image_viewer_screen.dart';

void main() {
  log('Aurora app starting', name: 'Main');
  runApp(const AuroraApp());
}

class AuroraApp extends StatelessWidget {
  const AuroraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          ImageCubit(repository: ImageRepository(client: http.Client()))
            ..fetchImage(),
      child: MaterialApp(
        title: 'Aurora',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const ImageViewerScreen(),
      ),
    );
  }
}
