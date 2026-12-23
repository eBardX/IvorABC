// © 2026 John Gary Pusey (see LICENSE.md)

/// A structured representation of an ABC `P:` (parts) field value in the tune
/// header.
///
/// A `P:` field in the tune _header_ declares the overall part play order,
/// optionally with repeat counts and nested groups:
///
/// ```
/// P:ABABCDCD
/// P:A2B(CD)3
/// ```
///
/// For the `P:` field in the tune _body_ (a single part label such as `P:A`),
/// see ``ABCPart`` and ``ABCField/part(_:)``.
///
/// ## Accessing the play order
///
/// The ``items`` property provides the structured tree of parts and groups.
/// The ``expansion`` property provides the same information as a flat string
/// of part letters in play order — for example, `P:A2B(CD)3` expands to
/// `"AABCDCDCD"`. Choose whichever form suits your use case.
///
/// See §3.1.9 (“Parts”) of the ABC 2.1 standard.
public struct ABCPartSequence {

    // MARK: Public Initializers

    /// Creates a new part sequence with the given items, or `nil` if `items` is
    /// empty or expands to more than 10,000 parts.
    ///
    /// - Parameter items:  The top-level items in the sequence. Must be
    ///                     non-empty, and must expand to at most 10,000 parts
    ///                     once every repeat count is applied.
    public init?(items: [Item]) {
        guard !items.isEmpty,
              let expansion = Self._expand(items)
        else { return nil }

        self.expansion = expansion
        self.items = items
    }

    // MARK: Public Instance Properties

    /// The play order as a flat string of part letters.
    ///
    /// This is the fully expanded form of ``items``: every repeat count is
    /// applied and every group is inlined, leaving a plain sequence of
    /// uppercase letters. For example:
    ///
    /// | `P:` value  | `expansion`      |
    /// |-------------|------------------|
    /// | `ABABCDCD`  | `"ABABCDCD"`     |
    /// | `A2B(CD)3`  | `"AABCDCDCD"`   |
    /// | `A`         | `"A"`            |
    ///
    /// A repeat count is always at least `1`. The ABC standard does not define
    /// a count of zero; the parser reads one as `1` (e.g. `A0` → `"A"`).
    ///
    /// The value is computed once during initialization and cached. Use
    /// ``items`` instead if you need the structured tree.
    public let expansion: String

    /// The top-level items in the sequence.
    ///
    /// Each element is either a single part letter (with an optional repeat
    /// count) or a parenthesized group of items (with an optional repeat
    /// count). Repeat counts are **not** pre-expanded; use ``expansion`` if you
    /// need a flat play list.
    public let items: [Item]
}

// MARK: -

extension ABCPartSequence {

    // MARK: Private Type Properties

    // Repeat counts multiply when groups nest, so a few characters of input
    // could otherwise demand an arbitrarily large expansion.
    private static let maximumExpansionLength = 10_000

    // MARK: Private Type Methods

    // Returns `nil` if the expansion would exceed `maximumExpansionLength`.
    private static func _expand(_ items: [Item]) -> String? {
        var result = ""

        for item in items {
            let unit: String
            let count: UInt

            switch item {
            case let .group(children, repeatCount):
                guard let expandedChildren = _expand(children)
                else { return nil }

                unit = expandedChildren
                count = repeatCount.uintValue

            case let .part(part, repeatCount):
                unit = formatPart(part)
                count = repeatCount.uintValue
            }

            guard !unit.isEmpty
            else { continue }

            let remainingLength = maximumExpansionLength - result.utf8.count

            guard count <= UInt(remainingLength / unit.utf8.count)
            else { return nil }

            result += String(repeating: unit,
                             count: Int(count))
        }

        return result
    }
}

// MARK: - Equatable

extension ABCPartSequence: Equatable {
}

// MARK: - Sendable

extension ABCPartSequence: Sendable {
}
