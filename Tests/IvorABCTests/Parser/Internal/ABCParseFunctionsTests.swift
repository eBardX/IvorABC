// © 2025–2026 John Gary Pusey (see LICENSE.md)

@testable import IvorABC
import Testing
import XestiTools

struct ABCParseFunctionsTests {
}

// MARK: -

extension ABCParseFunctionsTests {
    @Test
    func normalize() {
        #expect(IvorABC.normalize("  xyzzy  \\% keep  ") == "xyzzy % keep")
        #expect(IvorABC.normalize("  xyzzy  \\% keep  % ignore  ") == "xyzzy % keep % ignore")
        #expect(IvorABC.normalize("  xyzzy  % ignore  ") == "xyzzy % ignore")
        #expect(IvorABC.normalize("  xyzzy  %ignore \\% keep  ") == "xyzzy %ignore % keep")
    }

    @Test
    func parseBrokenRhythm_allForms() {
        #expect(parseBrokenRhythm("<") == .reverseDotted)
        #expect(parseBrokenRhythm("<<") == .reverseDoubleDotted)
        #expect(parseBrokenRhythm("<<<") == .reverseTripleDotted)
        #expect(parseBrokenRhythm(">") == .dotted)
        #expect(parseBrokenRhythm(">>") == .doubleDotted)
        #expect(parseBrokenRhythm(">>>") == .tripleDotted)
        #expect(parseBrokenRhythm("<>") == nil)
    }

    @Test
    func parseDirectiveName_validatesName() {
        #expect(parseDirectiveName("abc-version") == .abcVersion)
        #expect(parseDirectiveName("") == nil)
        #expect(parseDirectiveName("1bad") == nil)
    }

    @Test
    func parseElemskip_failure() {
        #expect(parseElemskip("") == nil)
        #expect(parseElemskip("abc") == nil)
    }

    @Test
    func parseElemskip_success() {
        #expect(parseElemskip(" 3 ") == .integer(3))
        #expect(parseElemskip("1.5") == .decimal(1.5))
    }

    @Test
    func parseLength_failure() {
        #expect(parseLength("") == nil)
        #expect(parseLength("3//2") == nil)
    }

    @Test
    func parseLength_success() {
        #expect(parseLength("/") == makeLength(1, 2))
        #expect(parseLength("//") == makeLength(1, 4))
        #expect(parseLength("///") == makeLength(1, 8))
        #expect(parseLength("/2") == makeLength(1, 2))
        #expect(parseLength("2") == makeLength(2, 1))
        #expect(parseLength("3") == makeLength(3, 1))
        #expect(parseLength("3/") == makeLength(3, 2))
        #expect(parseLength("3/2") == makeLength(3, 2))
        #expect(parseLength("4") == makeLength(4, 1))
        #expect(parseLength("8") == makeLength(8, 1))
    }

    @Test
    func parseMacro_failure() {
        #expect(parseMacro("bogus") == nil)
        #expect(parseMacro("=C") == nil)
        #expect(parseMacro("~G2=") == nil)
    }

    @Test
    func parseMacro_success() {
        #expect(parseMacro("~n = !trill!n") == makeMacro("~n", "!trill!n"))
    }

    @Test
    func parseRefNumber_failure() {
        #expect(parseReferenceNumber("") == nil)
        #expect(parseReferenceNumber("0") == nil)
    }

    @Test
    func parseRefNumber_success() {
        #expect(parseReferenceNumber("1") == makeReferenceNumber(1))
        #expect(parseReferenceNumber("007") == makeReferenceNumber(7))
        #expect(parseReferenceNumber("5836472") == makeReferenceNumber(5_836_472))
    }

    @Test
    func parseShorthand_validatesCharacter() {
        #expect(parseShorthand(".") == .dot)
        #expect(parseShorthand("~") == .tilde)
        #expect(parseShorthand("h") == .hLower)
        #expect(parseShorthand("W") == .wUpper)
        #expect(parseShorthand("x") == nil)
    }

    @Test
    func parseTuplet_failure() {
        #expect(parseTuplet("") == nil)
        #expect(parseTuplet("(3:::") == nil)
    }

    @Test
    func parseTuplet_success() {
        #expect(parseTuplet("(3") == (3, nil, nil))
        #expect(parseTuplet("(3::") == (3, nil, nil))
        #expect(parseTuplet("(3:2") == (3, 2, nil))
        #expect(parseTuplet("(3:2:3") == (3, 2, 3))
        #expect(parseTuplet("(3::2") == (3, nil, 2))
        #expect(parseTuplet("(3:2:2") == (3, 2, 2))
        #expect(parseTuplet("(3:2:4") == (3, 2, 4))
    }

    @Test
    func tidy() {
        #expect(IvorABC.tidy("  xyzzy  \\% keep  ") == "xyzzy  \\% keep")
        #expect(IvorABC.tidy("  xyzzy  \\% keep  % ignore  ") == "xyzzy  \\% keep")
        #expect(IvorABC.tidy("  xyzzy  % ignore  ") == "xyzzy")
        #expect(IvorABC.tidy("  xyzzy  %ignore \\% keep  ") == "xyzzy")
    }

    @Test
    func trim() {
        #expect(IvorABC.trim("  xyzzy  \\% keep  ") == "xyzzy  \\% keep")
        #expect(IvorABC.trim("  xyzzy  \\% keep  % ignore  ") == "xyzzy  \\% keep  % ignore")
        #expect(IvorABC.trim("  xyzzy  % ignore  ") == "xyzzy  % ignore")
        #expect(IvorABC.trim("  xyzzy  %ignore \\% keep  ") == "xyzzy  %ignore \\% keep")
    }

    @Test
    func trimPrefix() {
        #expect(IvorABC.trimPrefix("  xyzzy  \\% keep  ") == "xyzzy  \\% keep  ")
        #expect(IvorABC.trimPrefix("  xyzzy  \\% keep  % ignore  ") == "xyzzy  \\% keep  % ignore  ")
        #expect(IvorABC.trimPrefix("  xyzzy  % ignore  ") == "xyzzy  % ignore  ")
        #expect(IvorABC.trimPrefix("  xyzzy  %ignore \\% keep  ") == "xyzzy  %ignore \\% keep  ")
    }

    @Test
    func trimSuffix() {
        #expect(IvorABC.trimSuffix("  xyzzy  \\% keep  ") == "  xyzzy  \\% keep")
        #expect(IvorABC.trimSuffix("  xyzzy  \\% keep  % ignore  ") == "  xyzzy  \\% keep  % ignore")
        #expect(IvorABC.trimSuffix("  xyzzy  % ignore  ") == "  xyzzy  % ignore")
        #expect(IvorABC.trimSuffix("  xyzzy  %ignore \\% keep  ") == "  xyzzy  %ignore \\% keep")
    }

    @Test
    func uncomment() {
        #expect(IvorABC.uncomment("% this is a comment").isEmpty)
        #expect(IvorABC.uncomment("this is not a comment") == "this is not a comment")
        #expect(IvorABC.uncomment("  xyzzy  \\% keep  ") == "  xyzzy  \\% keep  ")
        #expect(IvorABC.uncomment("  xyzzy  \\% keep  % ignore  ") == "  xyzzy  \\% keep  ")
        #expect(IvorABC.uncomment("  xyzzy  % ignore  ") == "  xyzzy  ")
        #expect(IvorABC.uncomment("  xyzzy  %ignore \\% keep  ") == "  xyzzy  ")
    }
}
