// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorABC
import Testing
import XestiTools

struct ABCGraceNotesTests {
}

// MARK: -

extension ABCGraceNotesTests {
    @Test
    func equality() {
        let note = makeNote(makePitch(.c, .natural, 4), makeLength(1))
        let a = makeGraceNotes([note], true)
        let b = makeGraceNotes([note], true)

        #expect(a == b)
    }

    @Test
    func inequality_chordVersusNotes() {
        let noteC = makeNote(makePitch(.c, .natural, 4), makeLength(1))
        let noteE = makeNote(makePitch(.e, .natural, 4), makeLength(1))
        let chord = makeChord([noteC, noteE], makeLength(1))
        let a = makeGraceNotes(elements: [.chord(chord)], false)
        let b = makeGraceNotes([noteC, noteE], false)

        #expect(a != b)
    }

    @Test
    func inequality_differentIsSlashed() {
        let note = makeNote(makePitch(.c, .natural, 4), makeLength(1))
        let a = makeGraceNotes([note], true)
        let b = makeGraceNotes([note], false)

        #expect(a != b)
    }

    @Test
    func inequality_differentNotes() {
        let noteC = makeNote(makePitch(.c, .natural, 4), makeLength(1))
        let noteD = makeNote(makePitch(.d, .natural, 4), makeLength(1))
        let a = makeGraceNotes([noteC], true)
        let b = makeGraceNotes([noteD], true)

        #expect(a != b)
    }

    @Test
    func init_nilForEmptyElements() {
        let graceNotes = ABCGraceNotes(elements: [],
                                       isSlashed: false)

        #expect(graceNotes == nil)
    }

    @Test
    func init_storesProperties() {
        let note = makeNote(makePitch(.c, .natural, 4), makeLength(1))
        let chord = makeChord([note], makeLength(2))
        let graceNotes = ABCGraceNotes(elements: [.note(note), .chord(chord)],
                                       isSlashed: true)

        #expect(graceNotes?.elements == [.note(note), .chord(chord)])
        #expect(graceNotes?.isSlashed == true)
    }
}
