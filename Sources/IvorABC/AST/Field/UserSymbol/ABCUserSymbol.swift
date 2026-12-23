// © 2025–2026 John Gary Pusey (see LICENSE.md)

/// An ABC user symbol mapping (`U:`).
///
/// Maps a shorthand character to a decoration or annotation, for example:
///
/// ```
/// U: ~ = !roll!
/// U: T = !trill!
/// U: H = "^fermata"
/// ```
///
/// The `.` shorthand cannot be redefined.
///
/// See §4.16 (“Redefinable symbols”) of the ABC 2.1 standard.
public struct ABCUserSymbol {

    // MARK: Public Initializers

    /// Creates a new user symbol mapping, or `nil` if `shorthand` is `.` (which
    /// cannot be redefined).
    ///
    /// - Parameter shorthand:   The shorthand character being mapped.
    /// - Parameter definition:  The decoration or annotation the shorthand maps
    ///                          to, or `nil` to de-assign the shorthand (making
    ///                          it undefined).
    public init?(shorthand: ABCShorthand,
                 definition: Definition?) {
        guard Self._isValid(shorthand, definition)
        else { return nil }

        self.definition = definition
        self.shorthand = shorthand
    }

    // MARK: Public Instance Properties

    /// The definition this shorthand maps to, or `nil` if the shorthand has
    /// been de-assigned.
    public let definition: Definition?

    /// The shorthand character being mapped.
    public let shorthand: ABCShorthand
}

// MARK: -

extension ABCUserSymbol {

    // MARK: Private Type Methods

    private static func _isValid(_ shorthand: ABCShorthand,
                                 _ definition: Definition?) -> Bool {
        shorthand != .dot   // not allowed to redefine `.`
    }
}

// MARK: - Equatable

extension ABCUserSymbol: Equatable {
}

// MARK: - Sendable

extension ABCUserSymbol: Sendable {
}
