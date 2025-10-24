import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';
import 'notes_event.dart';
import 'notes_state.dart';

class NotesBloc extends Bloc<NotesEvent, NotesState> {
  static const String _notesKey = 'app_notes';

  NotesBloc() : super(NotesInitial()) {
    on<LoadNotes>(_onLoadNotes);
    on<AddNote>(_onAddNote);
    on<UpdateNote>(_onUpdateNote);
    on<DeleteNote>(_onDeleteNote);
    on<SearchNotes>(_onSearchNotes);
    on<ClearSearch>(_onClearSearch);
  }

  Future<void> _onLoadNotes(
    LoadNotes event,
    Emitter<NotesState> emit,
  ) async {
    try {
      emit(NotesLoading());
      final prefs = await SharedPreferences.getInstance();
      final notesJson = prefs.getStringList(_notesKey) ?? [];
      
      final notes = notesJson
          .map((json) => Note.fromJson(jsonDecode(json)))
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      
      emit(NotesLoaded(
        notes: notes,
        filteredNotes: notes,
      ));
    } catch (e) {
      emit(NotesError('Ошибка загрузки заметок: $e'));
    }
  }

  Future<void> _onAddNote(
    AddNote event,
    Emitter<NotesState> emit,
  ) async {
    if (state is NotesLoaded) {
      final currentState = state as NotesLoaded;
      final now = DateTime.now();
      
      final newNote = Note(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: event.title,
        content: event.content,
        createdAt: now,
        updatedAt: now,
        style: event.style,
      );
      
      final updatedNotes = [newNote, ...currentState.notes];
      
      await _saveNotes(updatedNotes);
      
      final filteredNotes = _filterNotes(updatedNotes, currentState.searchQuery);
      
      emit(currentState.copyWith(
        notes: updatedNotes,
        filteredNotes: filteredNotes,
      ));
    }
  }

  Future<void> _onUpdateNote(
    UpdateNote event,
    Emitter<NotesState> emit,
  ) async {
    if (state is NotesLoaded) {
      final currentState = state as NotesLoaded;
      
      final updatedNotes = currentState.notes.map((note) {
        if (note.id == event.note.id) {
          return event.note.copyWith(updatedAt: DateTime.now());
        }
        return note;
      }).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      
      await _saveNotes(updatedNotes);
      
      final filteredNotes = _filterNotes(updatedNotes, currentState.searchQuery);
      
      emit(currentState.copyWith(
        notes: updatedNotes,
        filteredNotes: filteredNotes,
      ));
    }
  }

  Future<void> _onDeleteNote(
    DeleteNote event,
    Emitter<NotesState> emit,
  ) async {
    if (state is NotesLoaded) {
      final currentState = state as NotesLoaded;
      
      final updatedNotes = currentState.notes
          .where((note) => note.id != event.noteId)
          .toList();
      
      await _saveNotes(updatedNotes);
      
      final filteredNotes = _filterNotes(updatedNotes, currentState.searchQuery);
      
      emit(currentState.copyWith(
        notes: updatedNotes,
        filteredNotes: filteredNotes,
      ));
    }
  }

  void _onSearchNotes(
    SearchNotes event,
    Emitter<NotesState> emit,
  ) {
    if (state is NotesLoaded) {
      final currentState = state as NotesLoaded;
      final filteredNotes = _filterNotes(currentState.notes, event.query);
      
      emit(currentState.copyWith(
        filteredNotes: filteredNotes,
        searchQuery: event.query,
      ));
    }
  }

  void _onClearSearch(
    ClearSearch event,
    Emitter<NotesState> emit,
  ) {
    if (state is NotesLoaded) {
      final currentState = state as NotesLoaded;
      
      emit(currentState.copyWith(
        filteredNotes: currentState.notes,
        searchQuery: '',
      ));
    }
  }

  List<Note> _filterNotes(List<Note> notes, String query) {
    if (query.isEmpty) return notes;
    
    final lowercaseQuery = query.toLowerCase();
    return notes.where((note) {
      return note.title.toLowerCase().contains(lowercaseQuery) ||
            note.content.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  Future<void> _saveNotes(List<Note> notes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notesJson = notes
          .map((note) => jsonEncode(note.toJson()))
          .toList();
      await prefs.setStringList(_notesKey, notesJson);
    } catch (e) {
      print('Ошибка сохранения заметок: $e');
    }
  }
}
