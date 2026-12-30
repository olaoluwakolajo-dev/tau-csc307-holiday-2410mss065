import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const NotesTaskApp());
}

class NotesTaskApp extends StatelessWidget {
  const NotesTaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF16B8A6);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notes & Task Manager',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: teal,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F6FA),
      ),
      home: const HomeScreen(),
    );
  }
}
