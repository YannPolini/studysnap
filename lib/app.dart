import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/deck_provider.dart';
import 'screens/home_screen.dart';
import 'services/camera_service.dart';
import 'theme/app_theme.dart';

class StudySnapApp extends StatelessWidget {
  final DeckProvider? deckProvider;

  final CameraService? cameraService;

  const StudySnapApp({super.key, this.deckProvider, this.cameraService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<CameraService>(
            create: (_) => cameraService ?? CameraService()),
        ChangeNotifierProvider(
            create: (_) => (deckProvider ?? DeckProvider())..load()),
      ],
      child: MaterialApp(
        title: 'StudySnap',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const HomeScreen(),
      ),
    );
  }
}
