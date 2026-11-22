// © 2026 John Gary Pusey (see LICENSE.md)

extension ABCGraceNotes {

    // MARK: Public Nested Types

    /// One element of a grace note group: a single grace note, or a chord of
    /// grace notes.
    ///
    /// ABC 2.1 §4.12 doesn’t define a chord between the braces, but abcm2ps,
    /// abc2svg, abc2xml and abc2midi all accept one (`{[ce]d}c`).
    public enum Element {

        /// A chord of grace notes, written in square brackets.
        case chord(ABCChord)

        /// A single grace note.
        case note(ABCNote)
    }
}

// MARK: -

extension ABCGraceNotes.Element {

    // MARK: Public Instance Properties

    /// The notes of this element: the note itself, or the chord’s notes.
    public var notes: [ABCNote] {
        switch self {
        case let .chord(chord):
            chord.notes

        case let .note(note):
            [note]
        }
    }
}

// MARK: - Equatable

extension ABCGraceNotes.Element: Equatable {
}

// MARK: - Sendable

extension ABCGraceNotes.Element: Sendable {
}
