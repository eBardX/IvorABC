// © 2025–2026 John Gary Pusey (see LICENSE.md)

internal import XestiTokens
internal import XestiTools

extension Tokenizer.Token.Kind {

    // MARK: Internal Type Properties

    internal static let annotation         = Self("annotation")
    internal static let backquotes         = Self("backquotes")
    internal static let barLine            = Self("barLine")
    internal static let brokenRhythm       = Self("brokenRhythm")
    internal static let chordBegin         = Self("chordBegin")
    internal static let chordEnd           = Self("chordEnd")
    internal static let chordSuffix        = Self("chordSuffix")
    internal static let chordSymbol        = Self("chordSymbol")
    internal static let decoration         = Self("decoration")
    internal static let dottedSlurBegin    = Self("dottedSlurBegin")
    internal static let dottedSlurEnd      = Self("dottedSlurEnd")
    internal static let graceNotesBegin    = Self("graceNotesBegin")
    internal static let graceNotesEnd      = Self("graceNotesEnd")
    internal static let inlineField        = Self("inlineField")
    internal static let note               = Self("note")
    internal static let overlay            = Self("overlay")
    internal static let rest               = Self("rest")
    internal static let shorthand          = Self("shorthand")
    internal static let slurBegin          = Self("slurBegin")
    internal static let slurEnd            = Self("slurEnd")
    internal static let spacer             = Self("spacer")
    internal static let tuplet             = Self("tuplet")
    internal static let variantEnding      = Self("variantEnding")
    internal static let whitespace         = Self("whitespace")
}
