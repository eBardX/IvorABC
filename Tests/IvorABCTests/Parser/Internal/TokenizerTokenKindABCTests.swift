// © 2025–2026 John Gary Pusey (see LICENSE.md)

@testable import IvorABC
import Testing
import XestiTokens

struct TokenizerTokenKindABCTests {
}

// MARK: -

extension TokenizerTokenKindABCTests {
    @Test
    func allKindsAreDistinct() {
        let allKinds: [Tokenizer.Token.Kind] = [.annotation,
                                                .backquotes,
                                                .barLine,
                                                .brokenRhythm,
                                                .chordBegin,
                                                .chordEnd,
                                                .chordSuffix,
                                                .chordSymbol,
                                                .decoration,
                                                .dottedSlurBegin,
                                                .dottedSlurEnd,
                                                .graceNotesBegin,
                                                .graceNotesEnd,
                                                .inlineField,
                                                .note,
                                                .overlay,
                                                .rest,
                                                .shorthand,
                                                .slurBegin,
                                                .slurEnd,
                                                .spacer,
                                                .tuplet,
                                                .variantEnding,
                                                .whitespace]

        #expect(Set(allKinds.map(\.stringValue)).count == allKinds.count)
    }

    @Test
    func stringValue_matchesPropertyName() {
        #expect(Tokenizer.Token.Kind.annotation.stringValue == "annotation")
        #expect(Tokenizer.Token.Kind.backquotes.stringValue == "backquotes")
        #expect(Tokenizer.Token.Kind.barLine.stringValue == "barLine")
        #expect(Tokenizer.Token.Kind.brokenRhythm.stringValue == "brokenRhythm")
        #expect(Tokenizer.Token.Kind.chordBegin.stringValue == "chordBegin")
        #expect(Tokenizer.Token.Kind.chordEnd.stringValue == "chordEnd")
        #expect(Tokenizer.Token.Kind.chordSuffix.stringValue == "chordSuffix")
        #expect(Tokenizer.Token.Kind.chordSymbol.stringValue == "chordSymbol")
        #expect(Tokenizer.Token.Kind.decoration.stringValue == "decoration")
        #expect(Tokenizer.Token.Kind.dottedSlurBegin.stringValue == "dottedSlurBegin")
        #expect(Tokenizer.Token.Kind.dottedSlurEnd.stringValue == "dottedSlurEnd")
        #expect(Tokenizer.Token.Kind.graceNotesBegin.stringValue == "graceNotesBegin")
        #expect(Tokenizer.Token.Kind.graceNotesEnd.stringValue == "graceNotesEnd")
        #expect(Tokenizer.Token.Kind.inlineField.stringValue == "inlineField")
        #expect(Tokenizer.Token.Kind.note.stringValue == "note")
        #expect(Tokenizer.Token.Kind.overlay.stringValue == "overlay")
        #expect(Tokenizer.Token.Kind.rest.stringValue == "rest")
        #expect(Tokenizer.Token.Kind.shorthand.stringValue == "shorthand")
        #expect(Tokenizer.Token.Kind.slurBegin.stringValue == "slurBegin")
        #expect(Tokenizer.Token.Kind.slurEnd.stringValue == "slurEnd")
        #expect(Tokenizer.Token.Kind.spacer.stringValue == "spacer")
        #expect(Tokenizer.Token.Kind.tuplet.stringValue == "tuplet")
        #expect(Tokenizer.Token.Kind.variantEnding.stringValue == "variantEnding")
        #expect(Tokenizer.Token.Kind.whitespace.stringValue == "whitespace")
    }
}
