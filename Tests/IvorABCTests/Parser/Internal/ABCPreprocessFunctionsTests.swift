// © 2026 John Gary Pusey (see LICENSE.md)

import Foundation
@testable import IvorABC
import Testing

struct ABCPreprocessFunctionsTests {
}

// MARK: -

extension ABCPreprocessFunctionsTests {
    @Test
    func joinContinuationLines_joinsOnlyMusicLines() {
        #expect(joinContinuationLines(["AB\\", "CD"]) == ["ABCD"])
        #expect(joinContinuationLines(["AB\\"]) == ["AB"])
        #expect(joinContinuationLines(["AB\\", "K:C"]) == ["AB", "K:C"])
        #expect(joinContinuationLines(["T:a\\", "+:b"]) == ["T:a", "+:b"])
    }

    @Test
    func preprocess_bareFileID_noVersion_nilVersionNoDiagnostic() throws {
        // %abc with no dash is "unversioned" — not malformed
        let input = "%abc\nX:1\nT:Test\nK:C\nCDEF|\n"
        let data = Data(input.utf8)
        let (_, version, diagnostics) = try preprocess(data)

        #expect(version == nil)
        #expect(!diagnostics.contains { if case .malformedVersion = $0 { true } else { false } })
    }

    @Test
    func preprocess_charsetAliases_allRecognized() throws {
        let aliases = ["utf-8", "UTF-8", "utf8", "us-ascii", "ASCII"]

        for alias in aliases {
            let input = "%%abc-charset \(alias)\nX:1\nT:Test\nK:C\nCDEF|\n"
            let data = Data(input.utf8)
            let (_, _, diagnostics) = try preprocess(data)

            #expect(!diagnostics.contains { if case .unrecognizedCharset = $0 { true } else { false } },
                    "Expected alias '\(alias)' to be recognized")
        }
    }

    @Test
    func preprocess_continuationLines_areJoined() throws {
        // Music line with backslash continuation
        let input = "%abc-2.1\nX:1\nT:Test\nK:C\nCDEF\\\nGABc|\n"
        let data = Data(input.utf8)
        let (lines, _, _) = try preprocess(data)

        let musicLines = lines.filter { !$0.hasPrefix("%") && !$0.hasPrefix("X:") && !$0.hasPrefix("T:") && !$0.hasPrefix("K:") && !$0.isEmpty }

        #expect(musicLines.count == 1)
    }

    @Test
    func preprocess_doublePercentCharset_decodesWithDeclaredEncoding() throws {
        // ABC 2.0 with %%abc-charset iso-8859-1
        var bytes: [UInt8] = []
        bytes += "%%abc-charset iso-8859-1\n".utf8
        bytes += [0x58, 0x3a, 0x31, 0x0a]
        bytes += [0x54, 0x3a, 0x47, 0xe9, 0x6e, 0xe9, 0x72, 0x61, 0x6c, 0x65, 0x0a]
        bytes += [0x4b, 0x3a, 0x43, 0x0a]
        bytes += [0x43, 0x44, 0x45, 0x46, 0x7c, 0x0a]

        let data = Data(bytes)
        let (lines, version, diagnostics) = try preprocess(data)

        #expect(version == nil)
        #expect(diagnostics.isEmpty)

        let titleLine = lines.first { $0.hasPrefix("T:") }
        #expect(titleLine == "T:G\u{00E9}n\u{00E9}rale")
    }

    @Test
    func preprocess_doublePercentVersion_noFileID_resolvedAsVersion() throws {
        let input = "%%abc-version 2.0\nX:1\nT:Test\nK:C\nCDEF|\n"
        let data = Data(input.utf8)
        let (_, version, _) = try preprocess(data)

        #expect(version == .v2_0)
    }

    @Test
    func preprocess_duplicateCharset_emitsDuplicateCharsetDiagnostic() throws {
        let input = "%%abc-charset utf-8\n%%abc-charset iso-8859-1\nX:1\nT:Test\nK:C\nCDEF|\n"
        let data = Data(input.utf8)
        let (_, _, diagnostics) = try preprocess(data)

        #expect(diagnostics.contains(.duplicateCharset("iso-8859-1")))
    }

    @Test
    func preprocess_emptyData_returnsEmpty() throws {
        let (lines, version, diagnostics) = try preprocess(Data())

        #expect(lines.isEmpty)
        #expect(version == nil)
        #expect(diagnostics.isEmpty)
    }

    @Test(arguments: ["\n", "\r", "\r\n"])
    func preprocess_everyLineEnding_splitsAlike(_ lineEnding: String) throws {
        let input = ["%abc-2.1", "X:1", "T:Test", "K:C", "CDEF\\", "GABc|", "", "X:2"].joined(separator: lineEnding)
        let (lines, version, _) = try preprocess(Data(input.utf8))

        #expect(lines == ["X:1", "T:Test", "K:C", "CDEFGABc|", "", "X:2"])
        #expect(version == .v2_1)
    }

    @Test
    func preprocess_fieldContinuation_latin1_joinedCorrectly() throws {
        // Continuation in Latin-1 encoded file (no version line → Latin-1)
        // T:First line\n+:Second line
        var bytes: [UInt8] = []
        bytes += "X:1\n".utf8
        bytes += "T:First line\n".utf8
        bytes += "+:Second line\n".utf8
        bytes += "K:C\n".utf8
        bytes += "CDEF|\n".utf8

        let data = Data(bytes)
        let (lines, _, _) = try preprocess(data)

        let titleLine = lines.first { $0.hasPrefix("T:") }

        #expect(titleLine == "T:First line")

        let contLine = lines.first { $0.hasPrefix("+:") }

        #expect(contLine == "+:Second line")
    }

    @Test
    func preprocess_fileIDLine_isStrippedFromLines() throws {
        let input = "%abc-2.1\nX:1\nT:Test\nK:C\nCDEF|\n"
        let data = Data(input.utf8)
        let (lines, _, _) = try preprocess(data)

        #expect(!lines.contains { $0.hasPrefix("%abc") })
    }

    @Test
    func preprocess_fileIDVersion_takesHighestPrecedence() throws {
        let input = "%abc-2.1\n%%abc-version 2.0\nX:1\nT:Test\nK:C\nCDEF|\n"
        let data = Data(input.utf8)
        let (_, version, _) = try preprocess(data)

        #expect(version == .v2_1)
    }

    @Test
    func preprocess_instructionVersion_noFileID_resolvedAsVersion() throws {
        let input = "I:abc-version 2.0\nX:1\nT:Test\nK:C\nCDEF|\n"
        let data = Data(input.utf8)
        let (_, version, _) = try preprocess(data)

        #expect(version == .v2_0)
    }

    @Test
    func preprocess_iso8859_9_roundTrip() throws {
        // Turkish 'ş' is 0xFE in ISO-8859-9
        let input = "%%abc-charset iso-8859-9\nX:1\nT:"
        var bytes = [UInt8](input.utf8)

        bytes.append(0xfe)  // 'ş' in ISO-8859-9

        bytes += "\nK:C\nCDEF|\n".utf8

        let data = Data(bytes)
        let (lines, _, diagnostics) = try preprocess(data)

        #expect(!diagnostics.contains { if case .unrecognizedCharset = $0 { true } else { false } })

        let titleLine = lines.first { $0.hasPrefix("T:") }

        #expect(titleLine?.contains("ş") == true)
    }

    @Test(arguments: [("iso-8859-2", 0xb1, "ą"),
                      ("iso-8859-3", 0xa1, "Ħ"),
                      ("iso-8859-4", 0xb1, "ą"),
                      ("iso-8859-5", 0xb0, "\u{0410}"),
                      ("iso-8859-6", 0xc7, "\u{0627}"),
                      ("iso-8859-7", 0xe1, "α"),
                      ("iso-8859-8", 0xe0, "\u{05d0}"),
                      ("latin6", 0xb1, "ą")] as [(String, UInt8, String)])
    func preprocess_isoCharset_decodesHighByte(_ charset: String,
                                               _ byte: UInt8,
                                               _ expected: String) throws {
        let data = Data("%%abc-charset \(charset)\nT:".utf8) + [byte]
        let (lines, _, diagnostics) = try preprocess(data)

        #expect(lines.last == "T:\(expected)")
        #expect(diagnostics.isEmpty)
    }

    @Test
    func preprocess_malformedDirectiveVersion_fallsBackToNil_emitsMalformedDiagnostic() throws {
        // No %abc line; %%abc-version has bad value → malformed, version nil
        let input = "%%abc-version x.y\nX:1\nT:Test\nK:C\nCDEF|\n"
        let data = Data(input.utf8)
        let (_, version, diagnostics) = try preprocess(data)

        #expect(version == nil)
        #expect(diagnostics.contains(.malformedVersion("x.y")))
    }

    @Test
    func preprocess_malformedFileIDVersion_dashOnly_emitsMalformedVersionDiagnostic() throws {
        // %abc- with no version string is malformed
        let input = "%abc-\nX:1\nT:Test\nK:C\nCDEF|\n"
        let data = Data(input.utf8)
        let (_, version, diagnostics) = try preprocess(data)

        #expect(version == nil)
        #expect(diagnostics.contains(.malformedVersion("")))
    }

    @Test
    func preprocess_malformedFileIDVersion_emitsMalformedVersionAndNilVersion() throws {
        let input = "%abc-2.x\nX:1\nT:Test\nK:C\nCDEF|\n"
        let data = Data(input.utf8)
        let (_, version, diagnostics) = try preprocess(data)

        #expect(version == nil)
        #expect(diagnostics.contains(.malformedVersion("2.x")))
    }

    @Test
    func preprocess_malformedFileIDVersion_validDirective_usesDirectiveVersion() throws {
        // %abc-x.y is malformed; %%abc-version 2.0 is valid fallback
        let input = "%abc-x.y\n%%abc-version 2.0\nX:1\nT:Test\nK:C\nCDEF|\n"
        let data = Data(input.utf8)
        let (_, version, diagnostics) = try preprocess(data)

        #expect(version == .v2_0)
        #expect(diagnostics.contains(.malformedVersion("x.y")))
        #expect(!diagnostics.contains { if case .unrecognizedVersion = $0 { true } else { false } })
    }

    @Test
    func preprocess_nonUTF8BOM_emitsIgnoredByteOrderMarkDiagnostic() throws {
        // UTF-16 BE BOM followed by some ASCII content
        var bytes: [UInt8] = [0xfe, 0xff]  // UTF-16 BE BOM
        bytes += "X:1\nK:C\nCDEF|\n".utf8

        let data = Data(bytes)
        let (_, _, diagnostics) = try preprocess(data)

        #expect(diagnostics.contains(.ignoredByteOrderMark))
    }

    @Test(arguments: [[0x00, 0x00, 0xfe, 0xff],
                      [0xfe, 0xff],
                      [0xff, 0xfe],
                      [0xff, 0xfe, 0x00, 0x00]] as [[UInt8]])
    func preprocess_nonUTF8BOM_isStripped(_ byteOrderMark: [UInt8]) throws {
        let (lines, _, diagnostics) = try preprocess(Data(byteOrderMark) + Data("X:1".utf8))

        #expect(lines == ["X:1"])
        #expect(diagnostics == [.ignoredByteOrderMark])
    }

    @Test
    func preprocess_nosBOM_latin1Title_decodesAsLatin1() throws {
        // No %abc line → version nil → encoding ISO-8859-1
        // "T:Générale" where é = 0xE9 in ISO-8859-1
        var bytes: [UInt8] = []
        bytes += [0x58, 0x3a, 0x31, 0x0a]              // "X:1\n"
        bytes += [0x54,
                  0x3a,
                  0x47,
                  0xe9,
                  0x6e,
                  0xe9,
                  0x72,
                  0x61,
                  0x6c,
                  0x65,
                  0x0a]        // "T:Générale\n" (Latin-1)
        bytes += [0x4b, 0x3a, 0x43, 0x0a]              // "K:C\n"
        bytes += [0x43, 0x44, 0x45, 0x46, 0x7c, 0x0a] // "CDEF|\n"

        let data = Data(bytes)
        let (lines, version, diagnostics) = try preprocess(data)

        #expect(version == nil)
        #expect(diagnostics.isEmpty)

        let titleLine = lines.first { $0.hasPrefix("T:") }
        #expect(titleLine == "T:G\u{00E9}n\u{00E9}rale")
    }

    @Test
    func preprocess_recognizedVersion_noUnrecognizedVersionDiagnostic() throws {
        let input = "%abc-2.1\nX:1\nT:Test\nK:C\nCDEF|\n"
        let data = Data(input.utf8)
        let (_, version, diagnostics) = try preprocess(data)

        #expect(version == .v2_1)
        #expect(!diagnostics.contains { if case .unrecognizedVersion = $0 { true } else { false } })
    }

    @Test
    func preprocess_unknownCharset_emitsUnrecognizedCharsetAndFallsBackToLatin1() throws {
        let input = "%%abc-charset klingon\nX:1\nT:Test\nK:C\nCDEF|\n"
        let data = Data(input.utf8)
        let (_, _, diagnostics) = try preprocess(data)

        #expect(diagnostics.contains(.unrecognizedCharset("klingon")))
    }

    @Test
    func preprocess_unrecognizedVersion_emitsUnrecognizedVersionDiagnostic() throws {
        let input = "%abc-3.0\nX:1\nT:Test\nK:C\nCDEF|\n"
        let data = Data(input.utf8)
        let (_, version, diagnostics) = try preprocess(data)

        #expect(version == ABCVersion(major: 3, minor: 0))
        #expect(diagnostics.contains(.unrecognizedVersion(ABCVersion(major: 3, minor: 0))))
    }

    @Test
    func preprocess_utf8BOM_decodesAsUTF8() throws {
        // "T:Générale" encoded as UTF-8 with a leading BOM
        var bytes: [UInt8] = [0xef, 0xbb, 0xbf]   // UTF-8 BOM
        bytes += "%abc-2.1\nX:1\nT:G\u{00E9}n\u{00E9}rale\nK:C\nCDEF|\n".utf8

        let data = Data(bytes)
        let (lines, version, diagnostics) = try preprocess(data)

        #expect(version == .v2_1)
        #expect(diagnostics.isEmpty)

        let titleLine = lines.first { $0.hasPrefix("T:") }
        #expect(titleLine == "T:Générale")
    }

    @Test
    func preprocess_utf8BOM_overridesDeclaredCharsets() throws {
        let data = Data([0xef, 0xbb, 0xbf]) + Data("%%abc-charset latin1\n%%abc-charset ascii\nT:é".utf8)
        let (lines, _, diagnostics) = try preprocess(data)

        #expect(lines.last == "T:é")
        #expect(diagnostics == [.duplicateCharset("latin1"), .duplicateCharset("ascii")])
    }

    @Test
    func preprocess_utf8BOMOnly_returnsEmptyLines() throws {
        let data = Data([0xef, 0xbb, 0xbf])
        let (lines, version, diagnostics) = try preprocess(data)

        #expect(lines.isEmpty)
        #expect(version == nil)
        #expect(diagnostics.isEmpty)
    }

    @Test
    func preprocess_v20_explicitUTF8_invalidUTF8_emitsInvalidUTF8DiagnosticAndFallsBack() throws {
        // 2.0 with explicit utf-8 charset derives loose mode →
        // invalid UTF-8 falls back to ISO-8859-1 with diagnostic
        var bytes = [UInt8]("%abc-2.0\n%%abc-charset utf-8\nX:1\nT:".utf8)

        bytes.append(0xff)  // invalid UTF-8 byte

        bytes += "\nK:C\nCDEF|\n".utf8

        let data = Data(bytes)
        let (_, _, diagnostics) = try preprocess(data)

        #expect(diagnostics.contains(.invalidUTF8))
    }

    @Test
    func preprocess_v21_explicitLatin1Charset_decodesAsLatin1() throws {
        // %abc-2.1 would default to UTF-8, but explicit I:abc-charset overrides to Latin-1
        var bytes: [UInt8] = []
        bytes += "%abc-2.1\n".utf8
        bytes += "I:abc-charset iso-8859-1\n".utf8
        bytes += [0x58, 0x3a, 0x31, 0x0a]
        bytes += [0x54, 0x3a, 0x47, 0xe9, 0x6e, 0xe9, 0x72, 0x61, 0x6c, 0x65, 0x0a]
        bytes += [0x4b, 0x3a, 0x43, 0x0a]
        bytes += [0x43, 0x44, 0x45, 0x46, 0x7c, 0x0a]

        let data = Data(bytes)
        let (lines, version, diagnostics) = try preprocess(data)

        #expect(version == .v2_1)
        #expect(diagnostics.isEmpty)

        let titleLine = lines.first { $0.hasPrefix("T:") }
        #expect(titleLine == "T:G\u{00E9}n\u{00E9}rale")
    }

    @Test
    func preprocess_v21_invalidUTF8_throwsDataConversionFailed() {
        // 2.1 derives strict mode → invalid UTF-8 throws
        var bytes = [UInt8]("%abc-2.1\nX:1\nT:".utf8)

        bytes.append(0xff)  // invalid UTF-8 byte

        bytes += "\nK:C\nCDEF|\n".utf8

        let data = Data(bytes)

        #expect(throws: ABCParser.Error.dataConversionFailed) {
            try preprocess(data)
        }
    }
}
