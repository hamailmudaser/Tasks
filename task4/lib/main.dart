import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart'; //   THIS for locally store data
import 'providers/note_provider.dart';
import 'screens/add_note_screen.dart';
import 'screens/home_screen.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); //  ADD THIS
  await Hive.initFlutter(); // ADD THIS
  await Hive.openBox('notesBox'); //  Local storage box

  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NoteProvider(),
      child: MaterialApp(
        title: 'To-do App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: const Color(0xFF0B0B0D),
          cardColor: const Color(0xFF2F2F2F),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Color(0xFFFFC107),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (_) => const HomeScreen(),
          AddNoteScreen.routeName: (_) => const AddNoteScreen(),
        },
      ),
    );
  }
}
