// SPDX-License-Identifier: Apache-2.0
// The character set as far as the members of the string types name it, declared from
// https://developer.apple.com/documentation/foundation/characterset and the pages of the members
// below (docs/spec/Foundation/NSString.md, D74; docs/spec/Foundation/String.md, "Declarations").
// The members of the two sets of whitespace beyond the documented categories are the oracle's
// answers (NSString.md, A19).
// The newline characters are those of isNewline in Sources/CoreFoundation/CFUniChar.c of
// swiftlang/swift-corelibs-foundation; the ASCII characters each URL set allows are the masks of
// URLComponentAllowedMask in swiftlang/swift-foundation (FoundationEssentials/URL/URLParser.swift), which
// addingPercentEncoding(withAllowedCharacters:) reads.

public struct CharacterSet: Sendable {
    /// The six sets of URL components, which percent-encoding treats by their kind.
    enum URLComponent: Sendable {
        case query, path, user, password, host, fragment

        /// Bit n of the mask is set where ASCII character n is allowed; (high, low) are the bits
        /// of 64 to 127 and of 0 to 63.
        var mask: (high: UInt64, low: UInt64) {
            switch self {
            case .user, .password, .host: return (0x47ff_fffe_87ff_fffe, 0x2bff_7fd2_0000_0000)
            case .path: return (0x47ff_fffe_87ff_ffff, 0x2fff_ffd2_0000_0000)
            case .query, .fragment: return (0x47ff_fffe_87ff_ffff, 0xafff_ffd2_0000_0000)
            }
        }

        func allows(_ scalar: UInt32) -> Bool {
            guard scalar < 128 else {
                return false
            }
            let (high, low) = mask
            return scalar < 64 ? low >> scalar & 1 == 1 : high >> (scalar - 64) & 1 == 1
        }
    }

    private indirect enum Members: Sendable {
        case scalars(Set<UInt32>)
        case whitespaces, whitespacesAndNewlines, decimalDigits, letters, alphanumerics, newlines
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
                return isLetter(scalar) || isNumber(scalar)
            case .newlines:
                return (scalar >= 0x0A && scalar <= 0x0D) || scalar == 0x85 || scalar == 0x2028 || scalar == 0x2029
            case .url(let component):
                return component.allows(scalar)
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

    /// The URL component whose predefined set this is, if it is one.
    var urlComponent: URLComponent? {
        if case .url(let component) = members {
            return component
        }
        return nil
    }
}

/// A letter or mark of `letters` on the target, which leaves some of the standard library's out.
private func isLetter(_ scalar: UInt32) -> Bool {
    isLetterOrMark(scalar) && !isLetterLeftOutOnTarget(scalar)
}

private func isNumber(_ scalar: UInt32) -> Bool {
    switch assignedScalar(scalar)?.properties.generalCategory {
    case .decimalNumber, .letterNumber, .otherNumber: return true
    default: return false
    }
}
