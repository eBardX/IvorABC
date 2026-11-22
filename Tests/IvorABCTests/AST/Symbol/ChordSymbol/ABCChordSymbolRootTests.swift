// © 2026 John Gary Pusey (see LICENSE.md)

@testable import IvorABC
import Testing

struct ABCChordSymbolRootTests {
}

// MARK: -

extension ABCChordSymbolRootTests {
    @Test
    func equality() {
        #expect(ABCChordSymbol.Root.c == .c)
        #expect(ABCChordSymbol.Root.fSharp == .fSharp)
        #expect(ABCChordSymbol.Root.bFlat == .bFlat)
    }

    @Test
    func inequality() {
        #expect(ABCChordSymbol.Root.c != .cSharp)
        #expect(ABCChordSymbol.Root.bFlat != .b)
    }

    @Test
    func isPitchName() {
        let root: ABCChordSymbol.Root = .eFlat
        let pitchName: ABCPitchName = root

        #expect(pitchName == .eFlat)
    }
}
