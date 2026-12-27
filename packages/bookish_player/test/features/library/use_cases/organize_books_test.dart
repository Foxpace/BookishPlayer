import 'package:bookish_player/features/library/models/library_models.dart';
import 'package:bookish_player/features/library/use_cases/library_application.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../test_support/support/fakes/fake_library_test_support.dart';
import '../../../../test_support/support/fixtures.dart';

void main() {
  group('Organizing the library', () {
    late LibraryApplication application;
    late List<Audiobook> books;

    setUp(() {
      application = LibraryApplication(
        FakeLibraryBooks(),
        FakeLibraryArtwork(),
        FakeLibraryFiles(),
        FakeLibrarySettings(),
        (_) async {},
      );
      books = _books();
    });

    List<LibrarySection> organize({
      String query = '',
      LibraryFilter filter = LibraryFilter.all,
      LibrarySort sort = LibrarySort.recent,
      LibraryGrouping grouping = LibraryGrouping.none,
    }) => application.organizeBooks(
      books: books,
      query: query,
      filter: filter,
      sort: sort,
      grouping: grouping,
    );

    test('Given an ungrouped library, When a search matches no books, Then no sections remain', () {
      // GIVEN
      final original = List.of(books);

      // WHEN
      final sections = organize(query: 'missing title');

      // THEN
      expect(sections, isEmpty);
      expect(books, original);
    });

    test('Given searchable metadata, When searching with mixed case and spaces, Then matching books are returned', () {
      // GIVEN
      final searches = {
        ' ZEBra ': ['want'],
        ' baker ': ['new'],
        ' narrator ONE ': ['want'],
        ' saga ': ['active', 'new'],
        ' Shelf ': ['active', 'new'],
      };

      for (final entry in searches.entries) {
        // WHEN
        final results = organize(query: entry.key);

        // THEN
        expect(results.single.books.map((book) => book.id), entry.value);
      }
    });

    test('Given books in different listening states, When filtering, Then only matching books remain', () {
      // GIVEN
      final expectedByFilter = {
        LibraryFilter.wantToListen: 'want',
        LibraryFilter.notStarted: 'new',
        LibraryFilter.inProgress: 'active',
        LibraryFilter.finished: 'done',
        LibraryFilter.favorites: 'new',
      };

      for (final entry in expectedByFilter.entries) {
        // WHEN
        final sections = organize(filter: entry.key);

        // THEN
        expect(sections.single.books.single.id, entry.value);
      }
    });

    test('Given different playback and import dates, When sorting, Then each order preserves the original catalog', () {
      // GIVEN
      final expectedBySort = {
        LibrarySort.recent: ['active', 'done', 'new', 'want'],
        LibrarySort.title: ['new', 'done', 'active', 'want'],
        LibrarySort.author: ['want', 'active', 'new', 'done'],
        LibrarySort.remaining: ['done', 'active', 'want', 'new'],
        LibrarySort.added: ['done', 'new', 'active', 'want'],
      };

      for (final entry in expectedBySort.entries) {
        // WHEN
        final sections = organize(sort: entry.key);

        // THEN
        expect(sections.single.books.map((book) => book.id), entry.value);
        expect(books.map((book) => book.id), ['want', 'new', 'active', 'done']);
      }
    });

    test('Given each listening status, When grouping by status, Then each book has the corresponding section label', () {
      // WHEN
      final sections = organize(grouping: LibraryGrouping.listeningStatus);

      // THEN
      expect(
        {
          for (final section in sections)
            section.label: section.books.single.id,
        },
        {
          LibrarySectionLabel.wantToListen: 'want',
          LibrarySectionLabel.notStarted: 'new',
          LibrarySectionLabel.listening: 'active',
          LibrarySectionLabel.finished: 'done',
        },
      );
    });

    test('Given missing metadata, When grouping, Then unnamed sections use labels and named sections retain their order', () {
      // WHEN
      final authors = organize(grouping: LibraryGrouping.author);
      final series = organize(
        grouping: LibraryGrouping.series,
        sort: LibrarySort.title,
      );
      final folders = organize(grouping: LibraryGrouping.folder);

      // THEN
      expect(authors.first.label, LibrarySectionLabel.unknownAuthor);
      expect(authors.map((section) => section.title), [
        '',
        'Adam',
        'Baker',
        'Clark',
      ]);
      expect(series.first.label, LibrarySectionLabel.noSeries);
      expect(series.last.title, 'Saga');
      expect(series.last.books.map((book) => book.id), ['new', 'active']);
      expect(folders.first.label, LibrarySectionLabel.imported);
      expect(folders.last.title, 'Shelf');
    });
  });
}

List<Audiobook> _books() => [
  audiobookFixture(id: 'want').copyWith(
    title: 'Zebra',
    narrator: 'Narrator One',
    folder: '',
    durationMs: 3000000,
    statusOverride: .wantToListen,
    addedAt: fixtureTime.subtract(const Duration(days: 4)),
  ),
  audiobookFixture(id: 'new').copyWith(
    title: 'Alpha',
    author: 'Baker',
    series: 'Saga',
    folder: 'Shelf',
    isFavorite: true,
    addedAt: fixtureTime.subtract(const Duration(days: 2)),
  ),
  audiobookFixture(id: 'active').copyWith(
    title: 'Middle',
    author: 'Adam',
    series: 'Saga',
    folder: 'Shelf',
    positionMs: 1000000,
    addedAt: fixtureTime.subtract(const Duration(days: 3)),
    lastPlayedAt: fixtureTime,
  ),
  audiobookFixture(id: 'done').copyWith(
    title: 'Finished',
    author: 'Clark',
    folder: '',
    positionMs: 3600000,
    addedAt: fixtureTime.subtract(const Duration(days: 1)),
    completedAt: fixtureTime,
  ),
];
