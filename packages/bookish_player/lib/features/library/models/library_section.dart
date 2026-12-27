import 'package:freezed_annotation/freezed_annotation.dart';

import 'audiobook.dart';
import 'library_section_label.dart';

part 'library_section.freezed.dart';

@freezed
abstract class LibrarySection with _$LibrarySection {
  const factory LibrarySection({
    required List<Audiobook> books,
    @Default('') String title,
    LibrarySectionLabel? label,
  }) = _LibrarySection;
}
