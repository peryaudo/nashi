// SPDX-License-Identifier: Apache-2.0
// The character set as far as the members of the string class name it, declared from
// https://developer.apple.com/documentation/foundation/characterset and the pages of the six
// members below (docs/spec/Foundation/NSString.md, D74, "What Nashi declares"). The other
// members and the conformances of the type are not declared. The members of the two sets of
// whitespace beyond the documented categories are the oracle's answers (A19).

public struct CharacterSet: Sendable {
    private enum Members: Sendable {
        case scalars(Set<UInt32>)
        case whitespaces, whitespacesAndNewlines, decimalDigits, letters
    }

    private let members: Members

    private init(_ members: Members) {
        self.members = members
    }

    public init() {
        self.init(.scalars([]))
    }

    public init(charactersIn string: String) {
        self.init(.scalars(Set(string.unicodeScalars.map { $0.value })))
    }

    public static var whitespaces: CharacterSet { CharacterSet(.whitespaces) }

    public static var whitespacesAndNewlines: CharacterSet { CharacterSet(.whitespacesAndNewlines) }

    public static var decimalDigits: CharacterSet { CharacterSet(.decimalDigits) }

    public static var letters: CharacterSet { CharacterSet(.letters) }

    /// Whether the set holds the scalar value; a surrogate without its partner is in no set
    /// but one made of it.
    func holds(_ scalar: UInt32) -> Bool {
        switch members {
        case .scalars(let set):
            return set.contains(scalar)
        case .whitespaces:
            return scalar == 0x09 || scalar == 0x200B || isSpaceSeparator(scalar)
        case .whitespacesAndNewlines:
            return (scalar >= 0x09 && scalar <= 0x0D) || scalar == 0x85 || scalar == 0x200B || scalar == 0x2028 || scalar == 0x2029 || isSpaceSeparator(scalar)
        case .decimalDigits:
            return assignedScalar(scalar)?.properties.generalCategory == .decimalNumber
        case .letters:
            return isLetterOrMark(scalar) && !isLetterLeftOutOnTarget(scalar)
        }
    }
}

extension StringProtocol {
    public func rangeOfCharacter(
        from aSet: CharacterSet,
        options mask: String.CompareOptions = [],
        range aRange: Range<Index>? = nil
    ) -> Range<Index>? {
        let bounds = aRange ?? startIndex..<endIndex
        let scalars = unicodeScalars[bounds]
        guard !scalars.isEmpty else { return nil }

        let backwards = mask.contains(.backwards)
        let match: Index?
        if mask.contains(.anchored) {
            let edge = backwards ? scalars.index(before: scalars.endIndex) : scalars.startIndex
            match = aSet.holds(scalars[edge].value) ? edge : nil
        } else if backwards {
            match = scalars.indices.reversed().first { aSet.holds(scalars[$0].value) }
        } else {
            match = scalars.indices.first { aSet.holds(scalars[$0].value) }
        }
        return match.map { $0..<scalars.index(after: $0) }
    }
}
