// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorABC
import Testing

struct ABCKeySignatureModeTests {
}

// MARK: -

extension ABCKeySignatureModeTests {
    @Test
    func allCasesAreDistinct() {
        let allCases: [ABCKeySignature.Mode] = [.aeolian,
                                                .dorian,
                                                .explicit,
                                                .ionian,
                                                .locrian,
                                                .lydian,
                                                .major,
                                                .minor,
                                                .mixolydian,
                                                .phrygian]

        for i in allCases.indices {
            for j in allCases.indices where i != j {
                #expect(allCases[i] != allCases[j])
            }
        }
    }

    @Test
    func effectiveMode_alias_resolvesToCanonicalMode() {
        #expect(ABCKeySignature.Mode.effectiveMode(for: .aeolian) == .minor)
        #expect(ABCKeySignature.Mode.effectiveMode(for: .ionian) == .major)
    }

    @Test
    func effectiveMode_otherModes_areUnchanged() {
        let modes: [ABCKeySignature.Mode] = [.dorian, .explicit, .locrian, .lydian, .major, .minor, .mixolydian, .phrygian]

        for mode in modes {
            #expect(ABCKeySignature.Mode.effectiveMode(for: mode) == mode)
        }
    }

    @Test
    func equality() {
        #expect(ABCKeySignature.Mode.major == .major)
        #expect(ABCKeySignature.Mode.minor == .minor)
        #expect(ABCKeySignature.Mode.dorian == .dorian)
        #expect(ABCKeySignature.Mode.mixolydian == .mixolydian)
    }
}
