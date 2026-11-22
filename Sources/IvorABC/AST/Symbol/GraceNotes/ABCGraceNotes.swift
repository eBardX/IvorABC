// © 2025–2026 John Gary Pusey (see LICENSE.md)

/// A group of grace notes in ABC notation.
///
/// See §4.12 (“Grace notes”) of the ABC 2.1 standard.
public struct ABCGraceNotes {

    // MARK: Public Initializers

    /// Creates a new grace note group with the provided elements and slash
    /// flag, or `nil` if `elements` is empty.
    ///
    /// - Parameter elements:   The notes and chords in the group, in order.
    ///                         Must not be empty.
    /// - Parameter isSlashed:  Whether the grace note group has a slash
    ///                         (acciaccatura).
    public init?(elements: [Element],
                 isSlashed: Bool) {
        guard Self._isValid(elements, isSlashed)
        else { return nil }

        self.elements = elements
        self.isSlashed = isSlashed
    }

    // MARK: Public Instance Properties

    /// The notes and chords in this grace note group, in order.
    public let elements: [Element]

    /// A Boolean value indicating whether this grace note group has a slash
    /// (acciaccatura).
    public let isSlashed: Bool
}

// MARK: -

extension ABCGraceNotes {

    // MARK: Private Type Methods

    private static func _isValid(_ elements: [Element],
                                 _ isSlashed: Bool) -> Bool {
        !elements.isEmpty
    }
}

// MARK: - Equatable

extension ABCGraceNotes: Equatable {
}

// MARK: - Sendable

extension ABCGraceNotes: Sendable {
}
