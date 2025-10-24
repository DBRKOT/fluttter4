import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/notes_bloc.dart';
import '../bloc/notes_event.dart';
import '../bloc/notes_state.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';
import '../models/note.dart';
import 'add_edit_note_screen.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    context.read<NotesBloc>().add(LoadNotes());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Заметки'),
        centerTitle: true,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () {
              _showSearchDialog();
            },
            child: const Text('Поиск'),
          ),
          BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) {
              if (state is SettingsLoaded) {
                return TextButton(
                  onPressed: () {
                    context.read<SettingsBloc>().add(ToggleTheme());
                  },
                  child: Text(
                    state.settings.isDarkTheme ? 'Светлая' : 'Тёмная',
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocConsumer<NotesBloc, NotesState>(
        listener: (context, state) {
          if (state is NotesError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is NotesLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state is NotesLoaded) {
            if (state.filteredNotes.isEmpty) {
              return _buildEmptyState();
            }

            return _buildNotesList(state.filteredNotes);
          }

          if (state is NotesError) {
            return _buildErrorState(state.message);
          }

          return const Center(
            child: Text('Заметки не загружены'),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditNoteScreen(),
            ),
          );
        },
        child: const Text('+'),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Нет заметок',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Нажмите + чтобы создать первую заметку',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Ошибка',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<NotesBloc>().add(LoadNotes());
            },
            child: const Text('Повторить'),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesList(List<Note> notes) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: notes.length,
      itemBuilder: (context, index) {
        final note = notes[index];
        return _buildNoteCard(note);
      },
    );
  }

  Widget _buildNoteCard(Note note) {
    final cardStyle = _getCardStyle(note.style);
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: cardStyle.elevation,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cardStyle.borderRadius),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddEditNoteScreen(note: note),
            ),
          );
        },
        borderRadius: BorderRadius.circular(cardStyle.borderRadius),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(cardStyle.borderRadius),
            color: cardStyle.backgroundColor,
            boxShadow: [
              BoxShadow(
                color: cardStyle.shadowColor.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        note.title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: cardStyle.textColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'delete') {
                          _showDeleteDialog(note);
                        }
                      },
                      itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Удалить'),
                      ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  note.content,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: cardStyle.textColor.withOpacity(0.8),
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      'Время: ',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cardStyle.textColor.withOpacity(0.6),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      _formatDate(note.updatedAt),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: cardStyle.textColor.withOpacity(0.6),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: cardStyle.styleContainerPadding,
                        vertical: cardStyle.styleContainerPadding / 2,
                      ),
                      decoration: BoxDecoration(
                        color: cardStyle.textColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(cardStyle.styleContainerBorderRadius),
                      ),
                      child: Text(
                        _getStyleName(note.style),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: cardStyle.textColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  _CardStyle _getCardStyle(NoteStyle style) {
    switch (style) {
      case NoteStyle.primary:
        return _CardStyle(
          backgroundColor: const Color(0xFFE91E63),
          textColor: Colors.white,
          shadowColor: const Color(0xFFE91E63),
          borderRadius: 12.0,
          elevation: 2.0,
          styleContainerBorderRadius: 12.0,
          styleContainerPadding: 8.0,
        );
      case NoteStyle.secondary:
        return _CardStyle(
          backgroundColor: const Color(0xFFF06292),
          textColor: Colors.white,
          shadowColor: const Color(0xFFF06292),
          borderRadius: 12.0,
          elevation: 2.0,
          styleContainerBorderRadius: 12.0,
          styleContainerPadding: 8.0,
        );
      case NoteStyle.accent:
        return _CardStyle(
          backgroundColor: const Color(0xFFEC407A),
          textColor: Colors.white,
          shadowColor: const Color(0xFFEC407A),
          borderRadius: 12.0,
          elevation: 2.0,
          styleContainerBorderRadius: 12.0,
          styleContainerPadding: 8.0,
        );
      case NoteStyle.warning:
        return _CardStyle(
          backgroundColor: const Color(0xFFAB47BC),
          textColor: Colors.white,
          shadowColor: const Color(0xFFAB47BC),
          borderRadius: 12.0,
          elevation: 2.0,
          styleContainerBorderRadius: 12.0,
          styleContainerPadding: 8.0,
        );
      case NoteStyle.success:
        return _CardStyle(
          backgroundColor: const Color(0xFF8E24AA),
          textColor: Colors.white,
          shadowColor: const Color(0xFF8E24AA),
          borderRadius: 12.0,
          elevation: 2.0,
          styleContainerBorderRadius: 12.0,
          styleContainerPadding: 8.0,
        );
    }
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

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays == 0) {
      return 'Сегодня ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Вчера';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} дн. назад';
    } else {
      return '${date.day}.${date.month}.${date.year}';
    }
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Поиск заметок'),
        content: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Введите текст для поиска...',
            labelText: 'Поиск',
          ),
          autofocus: true,
          onChanged: (value) {
            if (value.isEmpty) {
              context.read<NotesBloc>().add(ClearSearch());
            } else {
              context.read<NotesBloc>().add(SearchNotes(value));
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              _searchController.clear();
              context.read<NotesBloc>().add(ClearSearch());
              Navigator.pop(context);
            },
            child: const Text('Очистить'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(Note note) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить заметку'),
        content: Text('Вы уверены, что хотите удалить заметку "${note.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () {
              context.read<NotesBloc>().add(DeleteNote(note.id));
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

class _CardStyle {
  final Color backgroundColor;
  final Color textColor;
  final Color shadowColor;
  final double borderRadius;
  final double elevation;
  final double styleContainerBorderRadius;
  final double styleContainerPadding;

  const _CardStyle({
    required this.backgroundColor,
    required this.textColor,
    required this.shadowColor,
    required this.borderRadius,
    required this.elevation,
    required this.styleContainerBorderRadius,
    required this.styleContainerPadding,
  });
}
