import Foundation

/// Classifies the purpose of each markdown token when preparing for translation.
public enum TokenKind: String, Codable, Hashable {
    case translatable
    case protected
    case structural
}

/// Stable identifier wrapper for markdown tokens.
public struct TokenID: RawRepresentable, Hashable, Codable {
    public let rawValue: String

    public init(rawValue: String) {
        self.rawValue = rawValue
    }

    static func sequential(_ index: Int) -> TokenID {
        return TokenID(rawValue: "T\(index)")
    }
}

/// Generator used to emit stable token identifiers with deterministic ordering.
public final class TokenIDGenerator {
    private var counter: Int = 0

    public init() {}

    /// Returns the next identifier and increments the internal counter.
    public func nextTokenID() -> TokenID {
        counter += 1
        return TokenID.sequential(counter)
    }

    /// Returns the last assigned order index (equal to counter).
    public var lastOrder: Int {
        counter
    }

    /// Resets the generator back to the initial state.
    public func reset() {
        counter = 0
    }
}

/// Represents a single markdown token with all metadata required for deterministic reconstruction.
public struct Token: Hashable {
    public let id: TokenID
    public let kind: TokenKind
    public let text: String
    public let order: Int

    public init(id: TokenID, kind: TokenKind, text: String, order: Int) {
        self.id = id
        self.kind = kind
        self.text = text
        self.order = order
    }
}
