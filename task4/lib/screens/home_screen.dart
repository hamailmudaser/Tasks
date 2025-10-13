import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/note_provider.dart';
import 'add_note_screen.dart';
import 'note_detail_screen.dart';
import 'settings_screen.dart';
import '../widgets/note_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isSelectMode = false;
  bool _isSearching = false;
  List<String> _selectedNoteIds = [];
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<NoteProvider>(context);
    final notes = provider.notes
        .where(
          (note) =>
              note.title.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 60), // 👈 space before AppBar
            AppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: _isSearching
                  ? TextField(
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Search notes...',
                        border: InputBorder.none,
                      ),
                      style: const TextStyle(fontSize: 18),
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                    )
                  : const Text(
                      'To-Do List',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
              actions: [
                // ✅ Checkbox icon for select mode
                IconButton(
                  icon: Icon(
                    _isSelectMode
                        ? Icons.check_box
                        : Icons.check_box_outline_blank,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                  onPressed: () {
                    setState(() {
                      _isSelectMode = !_isSelectMode;
                      _selectedNoteIds.clear();
                    });
                  },
                ),

                // 🔍 Search icon
                IconButton(
                  icon: Icon(
                    _isSearching ? Icons.close : Icons.search,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                  onPressed: () {
                    setState(() {
                      _isSearching = !_isSearching;
                      _searchQuery = '';
                    });
                  },
                ),

                // ⚙️ Settings icon
                IconButton(
                  icon: Icon(
                    Icons.settings_outlined,
                    color: isDark ? Colors.white : Colors.black,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                  },
                ),
              ],
            ),

            // 📝 Notes list
            Expanded(
              child: notes.isEmpty
                  ? const Center(
                      child: Text(
                        'No notes found.',
                        style: TextStyle(fontSize: 18),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(top: 8, bottom: 80),
                      itemCount: notes.length,
                      itemBuilder: (ctx, i) {
                        final note = notes[i];
                        final isSelected = _selectedNoteIds.contains(note.id);
                        return GestureDetector(
                          onTap: _isSelectMode
                              ? () {
                                  setState(() {
                                    if (isSelected) {
                                      _selectedNoteIds.remove(note.id);
                                    } else {
                                      _selectedNoteIds.add(note.id);
                                    }
                                  });
                                }
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          NoteDetailScreen(noteId: note.id),
                                    ),
                                  );
                                },
                          child: Stack(
                            children: [
                              NoteCard(note: note),
                              if (_isSelectMode)
                                Positioned(
                                  right: 12,
                                  top: 12,
                                  child: Checkbox(
                                    value: isSelected,
                                    onChanged: (checked) {
                                      setState(() {
                                        if (checked == true) {
                                          _selectedNoteIds.add(note.id);
                                        } else {
                                          _selectedNoteIds.remove(note.id);
                                        }
                                      });
                                    },
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),

      // ✅ Floating Add Button (restored)
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFFFC107),
        onPressed: () {
          Navigator.pushNamed(context, AddNoteScreen.routeName);
        },
        child: const Icon(Icons.add, color: Colors.black),
      ),

      // ✅ Bottom bar (changes for select mode)
      bottomNavigationBar: _isSelectMode
          ? Container(
              color: isDark ? const Color(0xFF1C1C1E) : Colors.grey[200],
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 10,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isSelectMode = false;
                        _selectedNoteIds.clear();
                      });
                    },
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _selectedNoteIds.isEmpty
                        ? null
                        : () => _confirmDelete(context, provider),
                    child: const Text(
                      'Delete',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            )
          : BottomNavigationBar(
              selectedItemColor: const Color(0xFFFFC107),
              unselectedItemColor: Colors.grey,
              backgroundColor: isDark
                  ? const Color(0xFF040404)
                  : Colors.grey.shade100,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_filled),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.folder_outlined),
                  label: 'Folders',
                ),
              ],
            ),
    );
  }

  void _confirmDelete(BuildContext context, NoteProvider provider) {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Delete selected notes?'),
          content: const Text('These notes will be deleted permanently.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                for (final id in _selectedNoteIds) {
                  provider.deleteNote(id);
                }
                setState(() {
                  _isSelectMode = false;
                  _selectedNoteIds.clear();
                });
                Navigator.of(context).pop();
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }
}
