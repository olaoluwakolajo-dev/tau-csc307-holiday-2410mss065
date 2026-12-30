
import 'package:material_ui/material_ui.dart';

import '../models/note.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;

  const NoteEditorScreen({
    super.key,
    this.note,
  });

  @override
  State<NoteEditorScreen> createState() =>
      _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  final Color navy = const Color(0xFF14233B);
  final Color teal = const Color(0xFF16B8A6);

  late TextEditingController _titleController;
  late TextEditingController _bodyController;

  bool _isTask = false;

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(
      text: widget.note?.title ?? '',
    );

    _bodyController = TextEditingController(
      text: widget.note?.body ?? '',
    );

    _isTask = widget.note?.isTask ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _saveNote() {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a title.'),
        ),
      );
      return;
    }

    final existingNote = widget.note;

    final Note savedNote;

    if (existingNote == null) {
      savedNote = Note.create(
        title: title,
        body: body,
        isTask: _isTask,
      );
    } else {
      savedNote = existingNote.copyWith(
        title: title,
        body: body,
        updatedAt: DateTime.now(),
        isTask: _isTask,
      );
    }

    Navigator.pop(context, savedNote);
  }

  Widget _buildTypeOption({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: selected
                ? navy
                : const Color(0xFFF4F6FA),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? navy
                  : const Color(0xFFE5E9F0),
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? teal : navy,
                size: 25,
              ),
              const SizedBox(height: 7),
              Text(
                label,
                style: TextStyle(
                  color: selected ? Colors.white : navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: teal),
      filled: true,
      fillColor: const Color(0xFFF4F6FA),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.note != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        title: Text(
          isEditing ? 'Edit Entry' : 'Create Entry',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _saveNote,
            icon: const Icon(Icons.save_outlined),
            tooltip: 'Save entry',
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEditing
                    ? 'Make your changes.'
                    : 'Capture your thoughts.',
                style: TextStyle(
                  color: navy,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Write something important or add a task '
                    'to keep track of.',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 27),

              const Text(
                'ENTRY TYPE',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  letterSpacing: 1,
                  color: Color(0xFF64748B),
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  _buildTypeOption(
                    label: 'Note',
                    icon: Icons.description_outlined,
                    selected: !_isTask,
                    onTap: () {
                      setState(() {
                        _isTask = false;
                      });
                    },
                  ),

                  const SizedBox(width: 12),

                  _buildTypeOption(
                    label: 'Task',
                    icon: Icons.check_circle_outline,
                    selected: _isTask,
                    onTap: () {
                      setState(() {
                        _isTask = true;
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 25),

              const Text(
                'TITLE',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  letterSpacing: 1,
                  color: Color(0xFF64748B),
                ),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                maxLength: 80,
                decoration: _decoration(
                  'Enter a title',
                  Icons.title,
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'DESCRIPTION',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 11,
                  letterSpacing: 1,
                  color: Color(0xFF64748B),
                ),
              ),

              const SizedBox(height: 10),

              TextField(
                controller: _bodyController,
                textCapitalization: TextCapitalization.sentences,
                minLines: 8,
                maxLines: 12,
                maxLength: 2000,
                decoration: InputDecoration(
                  hintText: 'Write your thoughts here...',
                  filled: true,
                  fillColor: Colors.white,
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: Color(0xFFE5E9F0),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: Color(0xFFE5E9F0),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              SizedBox(
                height: 54,
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveNote,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(
                    isEditing ? 'Save Changes' : 'Save Entry',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: teal,
                    foregroundColor: navy,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

