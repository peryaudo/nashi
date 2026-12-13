// SPDX-License-Identifier: Apache-2.0
// The character set as far as the members of the string types name it, declared from
// https://developer.apple.com/documentation/foundation/characterset and the pages of the members
// below (docs/spec/Foundation/NSString.md, D74; docs/spec/Foundation/String.md, "Declarations").
// The members of the two sets of whitespace beyond the documented categories are the oracle's
// answers (NSString.md, A19).

public struct CharacterSet: Sendable {
    private indirect enum Members: Sendable {
        case scalars(Set<UInt32>)
        case whitespaces, whitespacesAndNewlines, decimalDigits, letters, alphanumerics, newlines
        case punctuation
        case url(URLComponent)
        case inverted(Members)

        func holds(_ scalar: UInt32) -> Bool {
            switch self {
            case .scalars(let set):
                return set.contains(scalar)
            case .whitespaces:
                return scalar == 0x09 || scalar == 0x200B || isSpaceSeparator(scalar)
            case .whitespacesAndNewlines:
                return (scalar >= 0x09 && scalar <= 0x0D) || scalar == 0x85 || scalar == 0x200B || scalar == 0x2028 || scalar == 0x2029 || isSpaceSeparator(scalar)
            case .decimalDigits:
                return assignedScalar(scalar)?.properties.generalCategory == .decimalNumber
            case .letters:
                return isLetter(scalar)
            case .alphanumerics:
                return isAlphanumeric(scalar)
            case .newlines:
                return isNewlineScalar(scalar)
            case .punctuation:
                switch assignedScalar(scalar)?.properties.generalCategory {
                case .connectorPunctuation, .dashPunctuation, .openPunctuation, .closePunctuation,
                     .initialPunctuation, .finalPunctuation, .otherPunctuation:
                    return true
                default:
                    return false
                }
            case .url(let component):
                return component.contains(scalar)
            case .inverted(let members):
                return !members.holds(scalar)
            }
        }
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

    public static var alphanumerics: CharacterSet { CharacterSet(.alphanumerics) }

    public static var newlines: CharacterSet { CharacterSet(.newlines) }

    // https://developer.apple.com/documentation/foundation/characterset/punctuationcharacters
    public static var punctuationCharacters: CharacterSet { CharacterSet(.punctuation) }

    public static var urlQueryAllowed: CharacterSet { CharacterSet(.url(.query)) }

    public static var urlPathAllowed: CharacterSet { CharacterSet(.url(.path)) }

    public static var urlUserAllowed: CharacterSet { CharacterSet(.url(.user)) }

    public static var urlPasswordAllowed: CharacterSet { CharacterSet(.url(.password)) }

    public static var urlHostAllowed: CharacterSet { CharacterSet(.url(.host)) }

    public static var urlFragmentAllowed: CharacterSet { CharacterSet(.url(.fragment)) }

    public var inverted: CharacterSet {
        if case .inverted(let members) = members {
            return CharacterSet(members)
        }
        return CharacterSet(.inverted(members))
    }

    /// Scalar membership (docs/spec/Foundation/Locale.md, U12).
    public func contains(_ member: Unicode.Scalar) -> Bool {
        holds(member.value)
    }

    /// Whether the set holds the scalar value; a surrogate without its partner is in no set
    /// but one made of it.
    func holds(_ scalar: UInt32) -> Bool {
        members.holds(scalar)
    }

    /// An explicit supplementary-only set (or its inverse) searches whole scalars
    /// at a split lower bound even when the upper bound is inside a grapheme.
    var usesSupplementaryScalarSearch: Bool {
        let explicit: Members
        if case .inverted(let underlying) = members {
            explicit = underlying
        } else {
            explicit = members
        }
        guard case .scalars(let scalars) = explicit, !scalars.isEmpty else { return false }
        return scalars.allSatisfy { $0 > 0xFFFF }
    }

    /// The URL component whose predefined set this is, if it is one.
    var urlComponent: URLComponent? {
        if case .url(let component) = members {
            return component
        }
        return nil
    }
}

/// String.md Y5: letters also omits the Tangut ideographs in both blocks.
private func isLetter(_ scalar: UInt32) -> Bool {
    isLetterOrMark(scalar) && !isLetterLeftOutOnTarget(scalar)
        && !(0x17000...0x187F7).contains(scalar) && !(0x18D00...0x18D08).contains(scalar)
}

/// String.md Y5: alphanumerics adds the number categories to letters.
private func isAlphanumeric(_ scalar: UInt32) -> Bool {
    if isLetter(scalar) {
        return true
    }
    switch assignedScalar(scalar)?.properties.generalCategory {
    case .decimalNumber, .letterNumber, .otherNumber: return true
    default: return false
    }
}
