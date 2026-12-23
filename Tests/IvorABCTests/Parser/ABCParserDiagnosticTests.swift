// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorABC
import Testing

struct ABCParserDiagnosticTests {
}

// MARK: -

extension ABCParserDiagnosticTests {
    @Test
    func equality() {
        let a = ABCParser.Diagnostic.malformedVersion("2.x")
        let b = ABCParser.Diagnostic.malformedVersion("2.x")

        #expect(a == b)
    }

    @Test
    func inequality() {
        #expect(ABCParser.Diagnostic.malformedVersion("2.x") != ABCParser.Diagnostic.misplacedLine("2.x"))
    }

    @Test
    func message_duplicateCharset() {
        #expect(ABCParser.Diagnostic.duplicateCharset("ascii").message
            == "Charset ‘ascii’ was ignored; an earlier charset directive takes precedence")
    }

    @Test
    func message_ignoredByteOrderMark() {
        #expect(ABCParser.Diagnostic.ignoredByteOrderMark.message
            == "Non-UTF-8 byte order mark was ignored; it had no effect on how the content was decoded")
    }

    @Test
    func message_invalidUTF8() {
        #expect(ABCParser.Diagnostic.invalidUTF8.message
            == "Declared encoding could not decode the file content; falling back to ISO-8859-1")
    }

    @Test
    func message_malformedVersion() {
        let diagnostic = ABCParser.Diagnostic.malformedVersion("2.x")

        #expect(diagnostic.message.contains("2.x"))
    }

    @Test
    func message_misplacedLine() {
        let diagnostic = ABCParser.Diagnostic.misplacedLine("+:more")

        #expect(diagnostic.message.contains("+:more"))
    }

    @Test
    func message_unrecognizedCharset() {
        #expect(ABCParser.Diagnostic.unrecognizedCharset("bogus").message
            == "Unrecognized charset ‘bogus’; falling back to ISO-8859-1")
    }

    @Test
    func message_unrecognizedLine() {
        let diagnostic = ABCParser.Diagnostic.unrecognizedLine("%%%bogus")

        #expect(diagnostic.message.contains("%%%bogus"))
    }

    @Test
    func message_unrecognizedVersion() {
        let version = ABCVersion(major: 3, minor: 0)
        let diagnostic = ABCParser.Diagnostic.unrecognizedVersion(version)

        #expect(diagnostic.message.contains("3.0"))
    }
}
