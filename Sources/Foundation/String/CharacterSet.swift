// SPDX-License-Identifier: Apache-2.0
// The character set as far as the members of the string types name it, declared from
// https://developer.apple.com/documentation/foundation/characterset and the pages of the members
// below (docs/spec/Foundation/NSString.md, D74; docs/spec/Foundation/String.md, "Declarations").

public struct CharacterSet: Sendable {
    private indirect enum Members: Sendable {
        case scalars(Set<UInt32>)
        case whitespaces, whitespacesAndNewlines, decimalDigits, letters, alphanumerics, newlines
        case punctuation
        case url(URLComponent)
        case inverted(Members)

        func holds(_ scalar: UInt32) -> Bool {
            let category = Unicode.Scalar(scalar)?.properties.generalCategory
            switch self {
            case .scalars(let set):
                return set.contains(scalar)
            case .whitespaces:
                return scalar == 0x09 || category == .spaceSeparator
            case .whitespacesAndNewlines:
                return scalar == 0x09 || isNewlineScalar(scalar)
                    || category == .spaceSeparator || category == .lineSeparator || category == .paragraphSeparator
            case .decimalDigits:
                return category == .decimalNumber
            case .letters:
                return Self.isLetterCategory(category)
            case .alphanumerics:
                return Self.isLetterCategory(category) || category == .decimalNumber
                    || category == .letterNumber || category == .otherNumber
            case .newlines:
                return isNewlineScalar(scalar)
            case .punctuation:
                switch category {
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

        // NSString.md A19 and A38 describe the existing reference-string sets.
        func holdsForNSString(_ scalar: UInt32) -> Bool {
            switch self {
            case .whitespaces, .whitespacesAndNewlines:
                return scalar == 0x200B || holds(scalar)
            case .letters:
                return isLetterOrMark(scalar) && !isLetterLeftOutOnTarget(scalar)
            case .decimalDigits:
                return assignedScalar(scalar)?.properties.generalCategory == .decimalNumber
            case .inverted(let members):
                return !members.holdsForNSString(scalar)
            default:
                return holds(scalar)
            }
        }

        private static func isLetterCategory(_ category: Unicode.GeneralCategory?) -> Bool {
            switch category {
            case .uppercaseLetter, .lowercaseLetter, .titlecaseLetter, .modifierLetter, .otherLetter,
                 .nonspacingMark, .spacingMark, .enclosingMark:
                return true
            default:
                return false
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

    func holdsForNSString(_ scalar: UInt32) -> Bool {
        members.holdsForNSString(scalar)
    }

    /// The URL component whose predefined set this is, if it is one.
    var urlComponent: URLComponent? {
        if case .url(let component) = members {
            return component
        }
        return nil
    }
}
