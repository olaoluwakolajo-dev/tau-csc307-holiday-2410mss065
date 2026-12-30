import 'package:material_ui/material_ui.dart';

import '../models/note.dart';
import '../services/storage_service.dart';
import 'note_editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storage = StorageService();
  final TextEditingController _searchController =
  TextEditingController();

  final List<Note> _notes = [];

  final Color navy = const Color(0xFF14233B);
  final Color teal = const Color(0xFF16B8A6);
  final Color background = const Color(0xFFF4F6FA);

  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Load notes from local storage.
  Future<void> _loadNotes() async {
    try {
      final savedNotes = await _storage.loadNotes();

      if (!mounted) return;

      setState(() {
        _notes
          ..clear()
          ..addAll(savedNotes);
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage('Unable to load saved notes.');
    }
  }

  // Save all notes to local storage.
  Future<void> _saveNotes() async {
    try {
      final success = await _storage.saveNotes(_notes);

      if (!success && mounted) {
        _showMessage('Unable to save changes.');
      }
    } catch (error) {
      if (mounted) {
        _showMessage('An error occurred while saving.');
      }
    }
  }

  // Create a new note or edit an existing one.
  Future<void> _openEditor({Note? note}) async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(
        builder: (context) => NoteEditorScreen(note: note),
      ),
    );

    if (!mounted || result == null) return;

    setState(() {
      if (note == null) {
        _notes.add(result);
      } else {
        final index = _notes.indexWhere(
              (item) => item.id == result.id,
        );

        if (index != -1) {
          _notes[index] = result;
        }
      }
    });

    await _saveNotes();

    if (mounted) {
      _showMessage(
        note == null ? 'Entry created successfully.' : 'Changes saved.',
      );
    }
  }

  // Delete an entry and provide an Undo option.
  Future<void> _deleteNote(Note note) async {
    final index = _notes.indexWhere(
          (item) => item.id == note.id,
    );

    if (index == -1) return;

    setState(() {
      _notes.removeAt(index);
    });

    await _saveNotes();

    if (!mounted) return;

    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${note.title} deleted.'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: navy,
        action: SnackBarAction(
          label: 'UNDO',
          textColor: teal,
          onPressed: () async {
            setState(() {
              _notes.insert(
                index.clamp(0, _notes.length),
                note,
              );
            });

            await _saveNotes();
          },
        ),
      ),
    );
  }

  // Pin or unpin an entry.
  Future<void> _togglePin(Note note) async {
    final index = _notes.indexWhere(
          (item) => item.id == note.id,
    );

    if (index == -1) return;

    setState(() {
      _notes[index] = note.copyWith(
        isPinned: !note.isPinned,
        updatedAt: DateTime.now(),
      );
    });

    await _saveNotes();

    if (mounted) {
      _showMessage(
        note.isPinned ? 'Note unpinned.' : 'Note pinned.',
      );
    }
  }

  // Mark a task as complete or incomplete.
  Future<void> _toggleCompletion(
      Note note,
      bool completed,
      ) async {
    final index = _notes.indexWhere(
          (item) => item.id == note.id,
    );

    if (index == -1) return;

    setState(() {
      _notes[index] = note.copyWith(
        isCompleted: completed,
        updatedAt: DateTime.now(),
      );
    });

    await _saveNotes();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: navy,
      ),
    );
  }

  // Filter and sort notes.
  List<Note> get _visibleNotes {
    final filtered = _notes.where((note) {
      final matchesSearch =
          note.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              note.body.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesFilter =
          _selectedFilter == 'All' ||
              (_selectedFilter == 'Notes' && !note.isTask) ||
              (_selectedFilter == 'Tasks' && note.isTask);

      return matchesSearch && matchesFilter;
    }).toList();

    // Pinned items appear first. Recent updates follow.
    filtered.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }

      return b.updatedAt.compareTo(a.updatedAt);
    });

    return filtered;
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();

    return '${local.day.toString().padLeft(2, '0')}/'
        '${local.month.toString().padLeft(2, '0')}/'
        '${local.year}';
  }

  Widget _buildStatCard(
      String label,
      String value,
      IconData icon,
      ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.09),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Icon(icon, color: teal, size: 23),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(21, 25, 21, 24),
      decoration: BoxDecoration(
        color: navy,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(27),
          bottomRight: Radius.circular(27),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: teal.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.sticky_note_2_outlined,
                  color: teal,
                  size: 25,
                ),
              ),

              const SizedBox(width: 12),

              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'NOTES & TASKS',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        letterSpacing: 1.1,
                      ),
                    ),
                    Text(
                      'YOUR PERSONAL WORKSPACE',
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 9,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.auto_awesome,
                color: teal,
              ),
            ],
          ),

          const SizedBox(height: 24),

          const Text(
            'Your space,',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 22,
            ),
          ),

          const Text(
            'beautifully organized.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 9),

          const Text(
            'Capture ideas, organize tasks and keep '
                'important things close.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 23),

          Row(
            children: [
              _buildStatCard(
                'Total entries',
                '${_notes.length}',
                Icons.description_outlined,
              ),

              const SizedBox(width: 12),

              _buildStatCard(
                'Pinned items',
                '${_notes.where((n) => n.isPinned).length}',
                Icons.push_pin_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery = value.trim();
        });
      },
      decoration: InputDecoration(
        hintText: 'Search titles or note content...',
        prefixIcon: Icon(
          Icons.search_rounded,
          color: teal,
        ),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
          onPressed: () {
            _searchController.clear();

            setState(() {
              _searchQuery = '';
            });
          },
          icon: const Icon(Icons.close),
        )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: Color(0xFFE5E9F0),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: Color(0xFFE5E9F0),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: teal, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return Wrap(
      spacing: 9,
      children: ['All', 'Notes', 'Tasks'].map((filter) {
        final selected = _selectedFilter == filter;

        return ChoiceChip(
          label: Text(filter),
          selected: selected,
          onSelected: (_) {
            setState(() {
              _selectedFilter = filter;
            });
          },
          selectedColor: navy,
          backgroundColor: Colors.white,
          labelStyle: TextStyle(
            color: selected ? Colors.white : navy,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
          side: BorderSide(
            color: selected ? navy : const Color(0xFFE5E9F0),
          ),
          showCheckmark: false,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildNoteCard(Note note) {
    final accentColor = note.isTask
        ? const Color(0xFF286A8C)
        : teal;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE8ECF2),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(17),
        onTap: () => _openEditor(note: note),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  note.isTask
                      ? Icons.checklist_rounded
                      : Icons.description_outlined,
                  color: accentColor,
                  size: 22,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            note.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: navy,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              decoration: note.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),

                        if (note.isPinned)
                          Icon(
                            Icons.push_pin_rounded,
                            color: teal,
                            size: 15,
                          ),
                      ],
                    ),

                    const SizedBox(height: 6),

                    Text(
                      note.body.isEmpty
                          ? 'No description'
                          : note.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),

                    const SizedBox(height: 9),

                    Row(
                      children: [
                        Text(
                          note.isTask ? 'TASK' : 'NOTE',
                          style: TextStyle(
                            color: accentColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 9,
                            letterSpacing: 0.8,
                          ),
                        ),

                        const SizedBox(width: 9),

                        const Icon(
                          Icons.access_time,
                          size: 11,
                          color: Color(0xFF94A3B8),
                        ),

                        const SizedBox(width: 4),

                        Text(
                          _formatDate(note.updatedAt),
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 5),

              Column(
                children: [
                  if (note.isTask)
                    Checkbox(
                      value: note.isCompleted,
                      activeColor: teal,
                      onChanged: (value) {
                        if (value != null) {
                          _toggleCompletion(note, value);
                        }
                      },
                    ),

                  PopupMenuButton<String>(
                    tooltip: 'More options',
                    onSelected: (value) {
                      if (value == 'pin') {
                        _togglePin(note);
                      } else if (value == 'edit') {
                        _openEditor(note: note);
                      } else if (value == 'delete') {
                        _deleteNote(note);
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'pin',
                        child: Row(
                          children: [
                            Icon(
                              note.isPinned
                                  ? Icons.push_pin_outlined
                                  : Icons.push_pin,
                            ),
                            const SizedBox(width: 10),
                            Text(
                              note.isPinned ? 'Unpin' : 'Pin',
                            ),
                          ],
                        ),
                      ),

                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined),
                            SizedBox(width: 10),
                            Text('Edit'),
                          ],
                        ),
                      ),

                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                            SizedBox(width: 10),
                            Text('Delete'),
                          ],
                        ),
                      ),
                    ],
                    child: const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(
                        Icons.more_vert,
                        color: Color(0xFF64748B),
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final hasSearch = _searchQuery.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 42,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE8ECF2),
        ),
      ),
      child: Column(
        children: [
          Icon(
            hasSearch
                ? Icons.search_off_rounded
                : Icons.note_add_outlined,
            color: teal,
            size: 48,
          ),

          const SizedBox(height: 15),

          Text(
            hasSearch
                ? 'No matching entries'
                : 'Your workspace is empty',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            hasSearch
                ? 'Try a different search term.'
                : 'Create your first note or task to get started.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleNotes = _visibleNotes;

    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        title: const Text(
          'My Workspace',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: _isLoading
          ? Center(
        child: CircularProgressIndicator(color: teal),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSearchBar(),

                  const SizedBox(height: 22),

                  const Text(
                    'YOUR COLLECTION',
                    style: TextStyle(
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                      letterSpacing: 1,
                    ),
                  ),

                  const SizedBox(height: 12),

                  _buildFilterChips(),

                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedFilter == 'All'
                            ? 'All entries'
                            : '$_selectedFilter entries',
                        style: TextStyle(
                          color: navy,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Text(
                        '${visibleNotes.length} items',
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  if (visibleNotes.isEmpty)
                    _buildEmptyState()
                  else
                    ...visibleNotes.map(_buildNoteCard),
                ],
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        backgroundColor: teal,
        foregroundColor: navy,
        elevation: 3,
        icon: const Icon(Icons.add),
        label: const Text(
          'New Entry',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

