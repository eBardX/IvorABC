// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorABC
import Testing
import XestiTools

struct ABCGraceNotesElementTests {
}

// MARK: -

extension ABCGraceNotesElementTests {
    @Test
    func equality_chord() {
        let noteC = makeNote(makePitch(.c, .natural, 4), makeLength(1))
        let noteE = makeNote(makePitch(.e, .natural, 4), makeLength(1))
        let chord = makeChord([noteC, noteE], makeLength(1))

        #expect(ABCGraceNotes.Element.chord(chord) == .chord(chord))
    }

    @Test
    func equality_note() {
        let note = makeNote(makePitch(.c, .natural, 4), makeLength(1))

        #expect(ABCGraceNotes.Element.note(note) == .note(note))
    }

    @Test
    func inequality_chordVersusNote() {
        let note = makeNote(makePitch(.c, .natural, 4), makeLength(1))
        let chord = makeChord([note], makeLength(1))

        #expect(ABCGraceNotes.Element.chord(chord) != .note(note))
    }

    @Test
    func inequality_differentNotes() {
        let noteC = makeNote(makePitch(.c, .natural, 4), makeLength(1))
        let noteD = makeNote(makePitch(.d, .natural, 4), makeLength(1))

        #expect(ABCGraceNotes.Element.note(noteC) != .note(noteD))
    }

    @Test
    func notes_chord_returnsChordNotes() {
        let noteC = makeNote(makePitch(.c, .natural, 4), makeLength(1))
        let noteE = makeNote(makePitch(.e, .natural, 4), makeLength(1))
        let chord = makeChord([noteC, noteE], makeLength(2))

        #expect(ABCGraceNotes.Element.chord(chord).notes == [noteC, noteE])
    }

    @Test
    func notes_note_returnsSingleNote() {
        let note = makeNote(makePitch(.c, .natural, 4), makeLength(1))

        #expect(ABCGraceNotes.Element.note(note).notes == [note])
    }
}
