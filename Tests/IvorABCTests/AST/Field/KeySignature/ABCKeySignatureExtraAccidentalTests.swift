// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorABC
import Testing
import XestiTools

struct ABCKeySignatureExtraAccidentalTests {
}

// MARK: -

extension ABCKeySignatureExtraAccidentalTests {
    @Test
    func equality() {
        let a: ABCKeySignature.ExtraAccidental = makePitch(.f, .sharp, 4)
        let b: ABCKeySignature.ExtraAccidental = makePitch(.f, .sharp, 4)

        #expect(a == b)
    }

    @Test
    func inequality_differentAccidental() {
        let a: ABCKeySignature.ExtraAccidental = makePitch(.f, .sharp, 4)
        let b: ABCKeySignature.ExtraAccidental = makePitch(.f, .flat, 4)

        #expect(a != b)
    }

    @Test
    func isPitch() {
        let extra: ABCKeySignature.ExtraAccidental = makePitch(.b, .flat, 4)
        let pitch: ABCPitch = extra

        #expect(pitch.letter == .b)
        #expect(pitch.accidental == .flat)
    }
}
