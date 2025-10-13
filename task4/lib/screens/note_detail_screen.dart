import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/note_model.dart';
import '../providers/note_provider.dart';

class NoteDetailScreen extends StatefulWidget {
  final String noteId;
  const NoteDetailScreen({super.key, required this.noteId});

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  bool _isEditing = false;
  Note? _note;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _contentController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final provider = Provider.of<NoteProvider>(context);
    _note = provider.getById(widget.noteId);
    if (_note != null) {
      _titleController.text = _note!.title;
      _contentController.text = _note!.content;
    }
  }

  String formattedDate(DateTime date) {
    return DateFormat('d MMM yyyy • hh:mm a').format(date);
  }

  void _saveNote() {
    if (_note == null) return;
    final provider = Provider.of<NoteProvider>(context, listen: false);

    final updatedNote = _note!.copyWith(
      title: _titleController.text,
      content: _contentController.text,
      updatedAt: DateTime.now(),
    );

    provider.updateNote(updatedNote);
    setState(() {
      _note = updatedNote;
      _isEditing = false;
    });
  }

  void _toggleFavorite() {
    final provider = Provider.of<NoteProvider>(context, listen: false);
    provider.toggleFavorite(widget.noteId);
    setState(() {});
  }

  void _deleteNote() {
    final provider = Provider.of<NoteProvider>(context, listen: false);
    provider.deleteNote(widget.noteId);
    Navigator.pop(context);
  }

  void _shareNote() {
    Share.share("${_note!.title}\n\n${_note!.content}");
  }

  @override
  Widget build(BuildContext context) {
    if (_note == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text("Note not found")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(""),
        actions: [
          IconButton(
            icon: Icon(_note!.isFavorite ? Icons.star : Icons.star_border),
            onPressed: _toggleFavorite,
          ),
          IconButton(icon: const Icon(Icons.share), onPressed: _shareNote),
          IconButton(icon: const Icon(Icons.delete), onPressed: _deleteNote),
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: () {
              if (_isEditing) {
                _saveNote();
              } else {
                setState(() => _isEditing = true);
              }
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              formattedDate(_note!.createdAt),
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _titleController,
              readOnly: !_isEditing,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: "Title",
              ),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Expanded(
              child: TextField(
                controller: _contentController,
                readOnly: !_isEditing,
                maxLines: null,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  hintText: "Write something...",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
