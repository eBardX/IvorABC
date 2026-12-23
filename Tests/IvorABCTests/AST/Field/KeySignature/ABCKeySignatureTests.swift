// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorABC
import Testing
import XestiTools

struct ABCKeySignatureTests {
}

// MARK: -

extension ABCKeySignatureTests {
    @Test
    func accidentals_highlandPipesPreset() {
        #expect(ABCKeySignature.highlandPipesPreset.accidentals == [.c: .sharp, .f: .sharp, .g: .natural])
    }

    @Test
    func accidentals_standard() {
        #expect(makeKeySignature(.c, .major).accidentals.isEmpty)
        #expect(makeKeySignature(.d, .major).accidentals == [.c: .sharp, .f: .sharp])
        #expect(makeKeySignature(.f, .major).accidentals == [.b: .flat])
        #expect(makeKeySignature(.g, .ionian).accidentals == [.f: .sharp])
        #expect(makeKeySignature(.g, .aeolian).accidentals == [.b: .flat, .e: .flat])
    }

    @Test
    func accidentals_standardExplicit_onlyExtraAccidentals() {
        let sig = makeKeySignature(.d, .explicit, [makePitch(.f, .sharp, 5)])

        #expect(sig.accidentals == [.f: .sharp])
    }

    @Test
    func accidentals_standardWithExtraAccidentals_overlaysThem() {
        let sig = makeKeySignature(.d, .phrygian, [makePitch(.b, .natural, 4),
                                                   makePitch(.f, .sharp, 5)])

        #expect(sig.accidentals == [.b: .natural, .e: .flat, .f: .sharp])
    }

    @Test
    func accidentals_withoutKey_isEmpty() {
        let clef = ABCClef(name: .bass).require()

        #expect(ABCKeySignature.clefOnly(clef).accidentals.isEmpty)
        #expect(ABCKeySignature.empty.accidentals.isEmpty)
        #expect(ABCKeySignature.highlandPipes.accidentals.isEmpty)
    }

    @Test
    func equality_clefOnly() throws {
        let clef = try #require(ABCClef(name: "bass"))

        #expect(ABCKeySignature.clefOnly(clef) == .clefOnly(clef))
    }

    @Test
    func equality_empty() {
        #expect(ABCKeySignature.empty == .empty)
    }

    @Test
    func equality_highlandPipes() {
        #expect(ABCKeySignature.highlandPipes == .highlandPipes)
    }

    @Test
    func equality_highlandPipesPreset() {
        #expect(ABCKeySignature.highlandPipesPreset == .highlandPipesPreset)
    }

    @Test
    func equality_standard() {
        let sig = makeKeySignature(.g, .major)

        #expect(sig == makeKeySignature(.g, .major))
    }

    @Test
    func inequality() {
        #expect(ABCKeySignature.empty != .highlandPipes)
        #expect(ABCKeySignature.highlandPipes != .highlandPipesPreset)
        #expect(makeKeySignature(.g, .major) != makeKeySignature(.d, .major))
        #expect(makeKeySignature(.g, .major) != makeKeySignature(.g, .minor))
        #expect(ABCKeySignature.empty != makeKeySignature(.c, .major))
    }
}
