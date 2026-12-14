// SPDX-License-Identifier: Apache-2.0

import FoundationEssentials

extension CharacterSet {
    enum URLComponent: Sendable {
        case query, path, user, password, host, fragment

        var mask: URLComponentAllowedMask {
            switch self {
            case .query: return .query
            case .path: return .path
            case .user: return .user
            case .password: return .password
            case .host: return .host
            case .fragment: return .fragment
            }
        }

        func contains(_ scalar: UInt32) -> Bool {
            guard let byte = UInt8(exactly: scalar) else { return false }
            // The host character set includes the IP-literal delimiters (String.md Y4).
            return mask.contains(byte) || (self == .host && ":[]".utf8.contains(byte))
        }
    }
}

extension StringProtocol {
    public func addingPercentEncoding(withAllowedCharacters allowedCharacters: CharacterSet) -> String? {
        let string = String(self)
        let mask: URLComponentAllowedMask
        switch allowedCharacters.urlComponent {
        case .path: return URLEncoder.percentEncode(path: string)
        case .host: return URLEncoder.percentEncode(host: string)
        case let component?: mask = component.mask
        case nil:
            var allowed: UInt128 = 0
            for scalar in UInt32(0)..<128 where allowedCharacters.holds(scalar) {
                allowed |= UInt128(1) << scalar
            }
            mask = URLComponentAllowedMask(rawValue: allowed)
        }
        return URLEncoder.percentEncode(string: string, component: mask, skipAlreadyEncoded: false)
    }

    public var removingPercentEncoding: String? {
        URLEncoder.percentDecode(string: String(self))
    }
}
