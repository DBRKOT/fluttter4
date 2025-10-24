import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/notes_bloc.dart';
import '../bloc/notes_event.dart';
import '../models/note.dart';

class AddEditNoteScreen extends StatefulWidget {
  final Note? note;

  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  NoteStyle _selectedStyle = NoteStyle.primary;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _contentController = TextEditingController();
    
    if (widget.note != null) {
      _isEditing = true;
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
      _selectedStyle = widget.note!.style;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Редактировать заметку' : 'Новая заметка'),
        centerTitle: true,
        elevation: 0,
        actions: [
          if (_isEditing)
            TextButton(
              onPressed: _showDeleteDialog,
              child: const Text('Удалить'),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Стиль заметки',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: NoteStyle.values.map((style) {
                        return _buildStyleChip(style);
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: 'Заголовок',
                hintText: 'Введите заголовок заметки',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Expanded(
              child: TextField(
                controller: _contentController,
                decoration: InputDecoration(
                  labelText: 'Содержимое',
                  hintText: 'Введите текст заметки',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Отмена'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveNote,
                    child: Text(_isEditing ? 'Сохранить' : 'Создать'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStyleChip(NoteStyle style) {
    final isSelected = _selectedStyle == style;
    
    return FilterChip(
      label: Text(_getStyleName(style)),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedStyle = style;
        });
      },
      avatar: Text(
        _getStyleLetter(style),
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: isSelected ? Colors.white : null,
        ),
      ),
      selectedColor: _getStyleColor(style),
      checkmarkColor: Colors.white,
    );
  }

  String _getStyleName(NoteStyle style) {
    switch (style) {
      case NoteStyle.primary:
        return 'Основная';
      case NoteStyle.secondary:
        return 'Вторичная';
      case NoteStyle.accent:
        return 'Акцентная';
      case NoteStyle.warning:
        return 'Важная';
      case NoteStyle.success:
        return 'Успех';
    }
  }

  String _getStyleLetter(NoteStyle style) {
    switch (style) {
      case NoteStyle.primary:
        return 'О';
      case NoteStyle.secondary:
        return 'В';
      case NoteStyle.accent:
        return 'А';
      case NoteStyle.warning:
        return 'В';
      case NoteStyle.success:
        return 'У';
    }
  }

  Color _getStyleColor(NoteStyle style) {
    switch (style) {
      case NoteStyle.primary:
        return const Color(0xFFE91E63);
      case NoteStyle.secondary:
        return const Color(0xFFF06292); 
      case NoteStyle.accent:
        return const Color(0xFFEC407A); 
      case NoteStyle.warning:
        return const Color(0xFFAB47BC);
      case NoteStyle.success:
        return const Color(0xFF8E24AA);
    }
  }

  void _saveNote() {
    final title = _titleController.text.trim();
    final content = _contentController.text.trim();
    
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Введите заголовок заметки'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Введите содержимое заметки'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    if (_isEditing) {
      final updatedNote = widget.note!.copyWith(
        title: title,
        content: content,
        style: _selectedStyle,
      );
      context.read<NotesBloc>().add(UpdateNote(updatedNote));
    } else {
      context.read<NotesBloc>().add(AddNote(
        title: title,
        content: content,
        style: _selectedStyle,
      ));
    }
    
    Navigator.pop(context);
  }

  void _showDeleteDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить заметку'),
        content: Text('Вы уверены что хотите удалить заметку "${widget.note!.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              context.read<NotesBloc>().add(DeleteNote(widget.note!.id));
              Navigator.pop(context); 
              Navigator.pop(context); 
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }
}
