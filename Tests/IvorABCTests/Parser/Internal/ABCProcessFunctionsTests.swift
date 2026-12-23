// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorABC
import Testing
import XestiTools

struct ABCProcessFunctionsTests {
}

// MARK: -

extension ABCProcessFunctionsTests {
    @Test
    func makeTunebook_blankLineEndsTuneHeader() throws {
        let lines: [ABCParser.Line] = [.field(.referenceNumber(makeReferenceNumber(1))),
                                       .empty,
                                       .field(.referenceNumber(makeReferenceNumber(2))),
                                       .field(.key(makeKeySignature(.c, .major)))]
        let (tunebook, droppedIndices) = try makeTunebook(.current, ABCParser.Policy(version: .current), lines)

        #expect(tunebook.tunes.count == 2)
        #expect(tunebook.tunes[0].body.isEmpty)
        #expect(droppedIndices.isEmpty)
    }

    @Test
    func makeTunebook_bodyContinuationMergesIntoPrecedingTextField() throws {
        let policy = ABCParser.Policy(version: .current)
        let lines: [ABCParser.Line] = [.field(.referenceNumber(makeReferenceNumber(1))),
                                       .field(.tuneTitle("Test")),
                                       .field(.key(makeKeySignature(.c, .major))),
                                       .field(.notes("first")),
                                       .continuation("second")]
        let (tunebook, _) = try makeTunebook(.current, policy, lines)
        let notes = tunebook.tunes[0].body.compactMap { entry -> String? in
            guard case let .field(.notes(text)) = entry
            else { return nil }

            return text.stringValue
        }.first

        #expect(notes == "first second")
    }

    @Test
    func makeTunebook_continuationMergesIntoEveryTextField() throws {
        let makeFields: [(ABCText) -> ABCField] = [ABCField.area,
                                                   ABCField.book,
                                                   ABCField.composer,
                                                   ABCField.discography,
                                                   ABCField.fileURL,
                                                   ABCField.group,
                                                   ABCField.history,
                                                   ABCField.notes,
                                                   ABCField.origin,
                                                   ABCField.remark,
                                                   ABCField.rhythm,
                                                   ABCField.source,
                                                   ABCField.transcription,
                                                   ABCField.tuneTitle,
                                                   ABCField.words]

        for makeField in makeFields {
            let lines: [ABCParser.Line] = [.field(.referenceNumber(makeReferenceNumber(1))),
                                           .field(makeField("first")),
                                           .continuation("second"),
                                           .field(.key(makeKeySignature(.c, .major)))]
            let (tunebook, _) = try makeTunebook(.current, ABCParser.Policy(version: .current), lines)

            #expect(tunebook.tunes[0].header[1] == .field(makeField("first second")))
        }
    }

    @Test
    func makeTunebook_fileHeaderContinuationMerges() throws {
        let lines: [ABCParser.Line] = [.field(.composer("first")),
                                       .continuation("second"),
                                       .empty,
                                       .field(.referenceNumber(makeReferenceNumber(1))),
                                       .field(.key(makeKeySignature(.c, .major)))]
        let (tunebook, _) = try makeTunebook(.current, ABCParser.Policy(version: .current), lines)

        #expect(tunebook.fileHeader == [.field(.composer("first second"))])
    }

    @Test
    func makeTunebook_isNotNormalized() throws {
        let policy = ABCParser.Policy(version: .current)
        let lines: [ABCParser.Line] = [.field(.referenceNumber(makeReferenceNumber(1))),
                                       .field(.tuneTitle("Test")),
                                       .field(.key(makeKeySignature(.c, .major)))]
        let (tunebook, _) = try makeTunebook(.current, policy, lines)

        #expect(!tunebook.isNormalized)
    }

    @Test
    func makeTunebook_missingTunesThrows() {
        let policy = ABCParser.Policy(version: .current)
        let lines: [ABCParser.Line] = []

        #expect(throws: ABCParser.Error.missingTunes) {
            try makeTunebook(.current, policy, lines)
        }
    }

    @Test
    func makeTunebook_orphanedContinuationInStrictModeThrows() {
        let policy = ABCParser.Policy(version: .current)
        let lines: [ABCParser.Line] = [.field(.referenceNumber(makeReferenceNumber(1))),
                                       .field(.tuneTitle("Test")),
                                       .field(.key(makeKeySignature(.c, .major))),
                                       .continuation("orphan")]

        #expect(throws: ABCParser.Error.orphanedContinuation) {
            try makeTunebook(.current, policy, lines)
        }
    }

    @Test
    func makeTunebook_orphanedFileHeaderContinuation() throws {
        let lines: [ABCParser.Line] = [.continuation("orphan"),
                                       .field(.referenceNumber(makeReferenceNumber(1))),
                                       .field(.key(makeKeySignature(.c, .major)))]
        let (_, droppedIndices) = try makeTunebook(nil, ABCParser.Policy(version: nil), lines)

        #expect(droppedIndices == [0])
        #expect(throws: ABCParser.Error.orphanedContinuation) {
            try makeTunebook(.current, ABCParser.Policy(version: .current), lines)
        }
    }

    @Test
    func makeTunebook_singlePartSequenceCollapsesToPartField() throws {
        let policy = ABCParser.Policy(version: .current)
        let lines: [ABCParser.Line] = [.field(.referenceNumber(makeReferenceNumber(1))),
                                       .field(.tuneTitle("Test")),
                                       .field(.key(makeKeySignature(.c, .major))),
                                       .field(.parts(makePartSequence([makePart(.a)])))]
        let (tunebook, _) = try makeTunebook(.current, policy, lines)

        expectFieldIsPart(tunebook.tunes[0].body.compactMap { entry -> ABCField? in
            guard case let .field(field) = entry
            else { return nil }

            return field
        }.first.require(),
                          .a)
    }
}
