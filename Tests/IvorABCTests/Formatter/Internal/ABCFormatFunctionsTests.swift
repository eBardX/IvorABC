// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorABC
import Testing
import XestiTools

struct ABCFormatFunctionsTests {
}

// MARK: -

extension ABCFormatFunctionsTests {
    @Test
    func formatField_elemskip() {
        let (letter, value) = formatField(.elemskip(.integer(3)))

        #expect(letter == "E")
        #expect(value == "3")
    }

    @Test
    func formatField_key() {
        let (letter, value) = formatField(.key(makeKeySignature(.c, .major)))

        #expect(letter == "K")
        #expect(value == "C major")
    }

    @Test
    func formatField_part() {
        let (letter, value) = formatField(.part(.a))

        #expect(letter == "P")
        #expect(value == "A")
    }

    @Test
    func formatField_referenceNumber() {
        let (letter, value) = formatField(.referenceNumber(makeReferenceNumber(7)))

        #expect(letter == "X")
        #expect(value == "7")
    }

    @Test
    func formatField_structuredFields() {
        let expected: [(ABCField, String, String)] = [(.instruction(makeDirective("MIDI", "program 1")), "I", "MIDI program 1"),
                                                      (.macro(makeMacro("~n", "!trill!n")), "m", "~n=!trill!n"),
                                                      (.meter(makeTimeSignature(3, 4)), "M", "3/4"),
                                                      (.parts(makePartSequence([makePart(.a, 2)])), "P", "A2"),
                                                      (.symbolLine(makeSymbolLine([.skip, .skip])), "s", "* *"),
                                                      (.tempo(makeTempo(1, 4, 120)), "Q", "1/4=120"),
                                                      (.userDefined(makeUserSymbol(.tUpper, makeDecoration("trill"))), "U", "T=!trill!"),
                                                      (.wordsAligned(makeAlignedWords([.syllable("a"), .syllable("b")])), "w", "a b")]

        for (field, letter, value) in expected {
            #expect(formatField(field) == (letter, value))
        }
    }

    @Test
    func formatField_textFields() {
        let expected: [(ABCField, String)] = [(.area("x"), "A"),
                                              (.book("x"), "B"),
                                              (.composer("x"), "C"),
                                              (.discography("x"), "D"),
                                              (.fileURL("x"), "F"),
                                              (.group("x"), "G"),
                                              (.history("x"), "H"),
                                              (.information("x"), "I"),
                                              (.notes("x"), "N"),
                                              (.origin("x"), "O"),
                                              (.remark("x"), "r"),
                                              (.rhythm("x"), "R"),
                                              (.source("x"), "S"),
                                              (.transcription("x"), "Z"),
                                              (.tuneTitle("x"), "T"),
                                              (.words("x"), "W")]

        for (field, letter) in expected {
            #expect(formatField(field) == (letter, "x"))
        }
    }

    @Test
    func formatField_tuneTitle() {
        let (letter, value) = formatField(.tuneTitle(ABCText(stringValue: "Test Tune").require()))

        #expect(letter == "T")
        #expect(value == "Test Tune")
    }

    @Test
    func formatField_unitNoteLength() {
        let (letter, value) = formatField(.unitNoteLength(makeLength(1, 8)))

        #expect(letter == "L")
        #expect(value == "1/8")
    }

    @Test
    func formatField_voice() {
        let (letter, value) = formatField(.voice(makeVoice("T1")))

        #expect(letter == "V")
        #expect(value == "T1")
    }

    @Test
    func formatPart_allLetters() {
        let parts: [ABCPart] = [.a,
                                .b,
                                .c,
                                .d,
                                .e,
                                .f,
                                .g,
                                .h,
                                .i,
                                .j,
                                .k,
                                .l,
                                .m,
                                .n,
                                .o,
                                .p,
                                .q,
                                .r,
                                .s,
                                .t,
                                .u,
                                .v,
                                .w,
                                .x,
                                .y,
                                .z]

        #expect(parts.map { formatPart($0) }.joined() == "ABCDEFGHIJKLMNOPQRSTUVWXYZ")
    }

    @Test
    func formatPart_returnsLetterForEachPart() {
        #expect(formatPart(.a) == "A")
        #expect(formatPart(.m) == "M")
        #expect(formatPart(.z) == "Z")
    }

    @Test
    func formatSymbol_barLine() {
        #expect(formatSymbol(.barLine(makeBarLine(.double))) == "||")
    }

    @Test
    func formatSymbol_note() {
        let note = makeNote(makePitch(.c, .omitted, 4), makeLength(1))

        #expect(formatSymbol(.note(note)) == "C")
    }

    @Test
    func formatSymbol_overlay() {
        #expect(formatSymbol(.overlay) == "&")
    }

    @Test
    func formatSymbol_remainingSymbols() {
        let note = makeNote(makePitch(.c, .omitted, 5), makeLength(1))
        let expected: [(ABCSymbol, String)] = [(.annotation(makeAnnotation(.above, "a")), "\"^a\""),
                                               (.brokenRhythm(.dotted), ">"),
                                               (.chord(makeChord([note], makeLength(1))), "[c]"),
                                               (.chordSymbol(ABCChordSymbol(name: .init(root: .g))), "\"G\""),
                                               (.decoration(makeDecoration("trill")), "!trill!"),
                                               (.graceNotes(makeGraceNotes([note], false)), "{c}"),
                                               (.inlineField(.part(.a)), "[P:A]"),
                                               (.rest(.regular(false, makeLength(1))), "z"),
                                               (.shorthand(.tilde), "~"),
                                               (.slur(.startRegular), "("),
                                               (.tuplet(makeTuplet(3)), "(3"),
                                               (.variantEnding(makeVariantEnding([1...1])), "[1")]

        for (symbol, text) in expected {
            #expect(formatSymbol(symbol) == text)
        }
    }

    @Test
    func formatSymbol_spacer() {
        #expect(formatSymbol(.spacer(makeLength(1))) == "y")
    }
}
