import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/foundation/result.dart';
import '../../../core/presentation/app_message.dart';
import '../use_cases/library_application.dart';
import '../models/library_models.dart';
import '../models/audiobook_removal_mode.dart';
import 'library_cubits.dart';

class LibraryCubit extends Cubit<LibraryState> {
  LibraryCubit(this._application) : super(const LibraryState());

  final LibraryApplication _application;

  Future<void> load() async {
    emit(state.copyWith(status: LibraryStatus.loading, message: null));
    await _loadLibraryAndEmit();
  }

  Future<bool> deleteBook(Audiobook book, AudiobookRemovalMode mode) async {
    return _removeBookAndEmit(book, mode);
  }

  void clearMessage() {
    emit(state.copyWith(status: LibraryStatus.ready, message: null));
  }

  void setGrouping(LibraryGrouping grouping) {
    _emitLibrary(state.copyWith(grouping: grouping));
  }

  Future<void> setLayout(LibraryLayout layout) async {
    emit(state.copyWith(layout: layout));
    if (await _application.setLayout(layout.name) case ResultFailure()) {
      _emitLayoutSaveFailure();
    }
  }

  void setQuery(String query) => _emitLibrary(state.copyWith(query: query));

  void setFilter(LibraryFilter filter) =>
      _emitLibrary(state.copyWith(filter: filter));

  void setSort(LibrarySort sort) => _emitLibrary(state.copyWith(sort: sort));

  void showPlaybackProgress(String bookId, Duration position) {
    final index = state.books.indexWhere((book) => book.id == bookId);
    if (index == -1) {
      return;
    }

    final book = state.books[index];
    final positionMs = position.inMilliseconds.clamp(0, book.durationMs);
    if (book.positionMs ~/ 1000 == positionMs ~/ 1000) {
      return;
    }

    final books = [...state.books];
    books[index] = book.copyWith(positionMs: positionMs);
    _emitLibrary(state.copyWith(books: books));
  }

  Future<void> toggleFavorite(Audiobook book) async {
    await _saveUpdatedBook(book.copyWith(isFavorite: !book.isFavorite));
  }

  Future<void> setListeningStatus(
    Audiobook book,
    ListeningStatus? status,
  ) async {
    await _saveUpdatedBook(
      book.copyWith(
        statusOverride: status,
        completedAt: status == ListeningStatus.finished
            ? (book.completedAt ?? DateTime.now())
            : null,
      ),
    );
  }

  Future<void> _saveUpdatedBook(Audiobook updated) async {
    await _saveUpdatedBookAndEmit(updated);
  }

  Future<void> _loadLibraryAndEmit() async {
    switch (await _application.load()) {
      case ResultSuccess(:final value):
        final layout = value.layout == LibraryLayout.grid.name
            ? LibraryLayout.grid
            : LibraryLayout.list;
        _emitLibrary(
          state.copyWith(
            status: LibraryStatus.ready,
            books: value.books,
            layout: layout,
          ),
        );
      case ResultFailure():
        _emitLibraryLoadFailure();
    }
  }

  void _emitLibraryLoadFailure() => emit(
    state.copyWith(
      status: LibraryStatus.failure,
      message: AppMessage.libraryLoadFailed,
      effectRevision: state.effectRevision + 1,
    ),
  );

  Future<bool> _removeBookAndEmit(
    Audiobook book,
    AudiobookRemovalMode mode,
  ) async {
    return switch (await _application.removeBook(book, mode)) {
      ResultSuccess() => _emitBookRemoved(book),
      ResultFailure() => _emitBookRemovalFailure(),
    };
  }

  bool _emitBookRemoved(Audiobook book) {
    _emitLibrary(
      state.copyWith(
        books: state.books.where((item) => item.id != book.id).toList(),
      ),
    );
    return true;
  }

  bool _emitBookRemovalFailure() {
    emit(
      state.copyWith(
        status: LibraryStatus.failure,
        message: AppMessage.bookRemovalFailed,
        effectRevision: state.effectRevision + 1,
      ),
    );
    return false;
  }

  void _emitLayoutSaveFailure() => emit(
    state.copyWith(
      message: AppMessage.libraryLayoutSaveFailed,
      effectRevision: state.effectRevision + 1,
    ),
  );

  Future<void> _saveUpdatedBookAndEmit(Audiobook updated) async {
    switch (await _application.saveBook(updated)) {
      case ResultSuccess():
        final books = [
          for (final book in state.books)
            if (book.id == updated.id) updated else book,
        ];
        _emitLibrary(state.copyWith(books: books));
      case ResultFailure():
        _emitBookUpdateFailure();
    }
  }

  void _emitBookUpdateFailure() => emit(
    state.copyWith(
      message: AppMessage.bookUpdateFailed,
      effectRevision: state.effectRevision + 1,
    ),
  );

  void _emitLibrary(LibraryState next) {
    final sections = _application.organizeBooks(
      books: next.books,
      query: next.query,
      filter: next.filter,
      sort: next.sort,
      grouping: next.grouping,
    );
    emit(next.copyWith(sections: sections));
  }
}
