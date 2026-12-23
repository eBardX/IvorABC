// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorABC
import Testing
import XestiTools

struct ABCSymbolLineParseFunctionsTests {
}

// MARK: -

extension ABCSymbolLineParseFunctionsTests {
    @Test
    func parseAnnotation_decodesAmpersandEntity() {
        #expect(parseAnnotation(Substring("\"<P&amp;L\"")) == makeAnnotation(.left, "P&L"))
    }

    @Test
    func parseAnnotation_decodesBackslash() {
        #expect(parseAnnotation(Substring("\"^a\\\\b\"")) == makeAnnotation(.above, "a\\b"))
    }

    @Test
    func parseAnnotation_decodesPercent() {
        #expect(parseAnnotation(Substring("\"^100\\%\"")) == makeAnnotation(.above, "100%"))
    }

    @Test
    func parseAnnotation_decodesUnicodeEscapeToQuote() {
        #expect(parseAnnotation(Substring("\"^a\\u0022b\"")) == makeAnnotation(.above, "a\"b"))
    }

    @Test
    func parseAnnotation_emptyQuotesReturnsNil() {
        #expect(parseAnnotation("\"") == nil)
        #expect(parseAnnotation("\"\"") == nil)
    }

    @Test
    func parseAnnotation_failure() {
        #expect(parseAnnotation("^a") == nil)
        #expect(parseAnnotation("\"a\"") == nil)
        #expect(parseAnnotation("\"^\"") == nil)
    }

    @Test
    func parseBarLine_descendingEndingRangeReturnsNil() {
        #expect(parseBarLine("|3-1") == nil)
        #expect(parseBarLine("|3-3")?.variantEnding == makeVariantEnding([3...3]))
    }

    @Test
    func parseBarLine_failure() {
        #expect(parseBarLine("") == nil)
        #expect(parseBarLine(":::") == nil)
        #expect(parseBarLine("x") == nil)
        #expect(parseBarLine("|0") == nil)
        #expect(parseBarLine("|x") == nil)
    }

    @Test
    func parseBarLine_nonstandardGlyphsMapToNearestKind() {
        #expect(parseBarLine("[||]")?.barLine == makeBarLine(.invisible))
        #expect(parseBarLine("[||")?.barLine == makeBarLine(.double))
        #expect(parseBarLine("||]")?.barLine == makeBarLine(.end))
        #expect(parseBarLine("|||")?.barLine == makeBarLine(.double))
    }

    @Test
    func parseBarLine_repeats() {
        #expect(parseBarLine("|:")?.barLine == makeBarLine(.repeat, followingPlayCount: 2))
        #expect(parseBarLine("::|")?.barLine == makeBarLine(.repeat, precedingPlayCount: 3))
        #expect(parseBarLine("::")?.barLine == makeBarLine(.repeat, precedingPlayCount: 2, followingPlayCount: 2))
        #expect(parseBarLine(":|::")?.barLine == makeBarLine(.repeat, precedingPlayCount: 2, followingPlayCount: 3))
    }

    @Test
    func parseBarLine_standardKinds() {
        #expect(parseBarLine("|")?.barLine == makeBarLine())
        #expect(parseBarLine(".|")?.barLine == makeBarLine(isDotted: true))
        #expect(parseBarLine("||")?.barLine == makeBarLine(.double))
        #expect(parseBarLine("[|")?.barLine == makeBarLine(.double))
        #expect(parseBarLine("|]")?.barLine == makeBarLine(.end))
        #expect(parseBarLine("[|]")?.barLine == makeBarLine(.invisible))
    }

    @Test
    func parseBarLine_withEndings() {
        let result = parseBarLine(":|1,3-5")

        #expect(result?.barLine == makeBarLine(.repeat, precedingPlayCount: 2))
        #expect(result?.variantEnding == makeVariantEnding([1...1, 3...5]))
    }

    @Test
    func parseChordSymbol_failure() {
        #expect(parseChordSymbol("G") == nil)
        #expect(parseChordSymbol("\"\"") == nil)
        #expect(parseChordSymbol("\"H\"") == nil)
    }

    @Test
    func parseChordSymbol_success() {
        #expect(parseChordSymbol("\"C#\"") == ABCChordSymbol(name: .init(root: .cSharp)))
        #expect(parseChordSymbol("\"Bbm7/Db\"") == ABCChordSymbol(name: .init(root: .bFlat, kind: "m7"),
                                                                  bass: .dFlat))
        #expect(parseChordSymbol("\"G(Em)\"") == ABCChordSymbol(name: .init(root: .g),
                                                                parenthesized: .init(root: .e, kind: "m")))
    }

    @Test
    func parseSymbolLine_emptyQuotesAreSkipped() {
        #expect(parseSymbolLine("\"\"") == makeSymbolLine([]))
        #expect(parseSymbolLine("* \"\" *") == makeSymbolLine([.skip, .skip]))
    }

    @Test
    func parseSymbolLine_failure() {
        #expect(parseSymbolLine("bogus") == nil)
        #expect(parseSymbolLine("!p! bogus !f!") == nil)
        #expect(parseSymbolLine(".") == nil)
        #expect(parseSymbolLine("~") == nil)
        #expect(parseSymbolLine("!!") == nil)
    }

    @Test
    func parseSymbolLine_legacyDecoration() {
        guard case let .decoration(decoration)? = parseSymbolLine("+trill+ ")?.elements.first
        else { Issue.record("Expected .decoration"); return }

        #expect(decoration == makeDecoration("trill"))
        #expect(decoration.dialect == .plus)
    }

    @Test
    func parseSymbolLine_success() {
        #expect(parseSymbolLine("") == makeSymbolLine([]))
        #expect(parseSymbolLine("*") == makeSymbolLine([.skip]))
        #expect(parseSymbolLine("**") == makeSymbolLine([.skip, .skip]))
        #expect(parseSymbolLine("!p!") == makeSymbolLine([.decoration(makeDecoration("p", .bang))]))
        #expect(parseSymbolLine("!pp!") == makeSymbolLine([.decoration(makeDecoration("pp", .bang))]))
        #expect(parseSymbolLine("!ped-up!") == makeSymbolLine([.decoration(makeDecoration("ped-up", .bang))]))
        #expect(parseSymbolLine("\"Am\"") == makeSymbolLine([.chordSymbol(ABCChordSymbol(name: .init(root: .a, kind: "m")))]))
        #expect(parseSymbolLine("\"^forte\"") == makeSymbolLine([.annotation(makeAnnotation(.above, "forte"))]))
        #expect(parseSymbolLine("\"_text\"") == makeSymbolLine([.annotation(makeAnnotation(.below, "text"))]))
        #expect(parseSymbolLine("!p! * * *") == makeSymbolLine([.decoration(makeDecoration("p", .bang)), .skip, .skip, .skip]))
        #expect(parseSymbolLine("!pp! * !f!") == makeSymbolLine([.decoration(makeDecoration("pp", .bang)),
                                                                 .skip,
                                                                 .decoration(makeDecoration("f", .bang))]))
        #expect(parseSymbolLine("\"Am\" * !trill!") == makeSymbolLine([.chordSymbol(ABCChordSymbol(name: .init(root: .a, kind: "m"))),
                                                                       .skip,
                                                                       .decoration(makeDecoration("trill", .bang))]))
        let aboveAnnotation = makeAnnotation(.above, "p")
        #expect(parseSymbolLine("\"^p\" \"Am\" *") == makeSymbolLine([.annotation(aboveAnnotation),
                                                                      .chordSymbol(ABCChordSymbol(name: .init(root: .a, kind: "m"))),
                                                                      .skip]))
    }

    @Test
    func parseSymbolLine_unterminatedDelimiter() {
        #expect(parseSymbolLine("!p") == nil)
        #expect(parseSymbolLine("+p") == nil)
        #expect(parseSymbolLine("\"Am") == nil)
    }

    @Test
    func parseVariantEnding_descendingRangeReturnsNil() {
        #expect(parseVariantEnding("[3-1") == nil)
        #expect(parseVariantEnding("[1,5-3") == nil)
    }

    @Test
    func parseVariantEnding_failure() {
        #expect(parseVariantEnding("1") == nil)
        #expect(parseVariantEnding("[") == nil)
        #expect(parseVariantEnding("[0") == nil)
        #expect(parseVariantEnding("[1-x") == nil)
        #expect(parseVariantEnding("[x") == nil)
    }

    @Test
    func parseVariantEnding_success() {
        #expect(parseVariantEnding("[1") == makeVariantEnding([1...1]))
        #expect(parseVariantEnding("[1,3-5") == makeVariantEnding([1...1, 3...5]))
    }
}
