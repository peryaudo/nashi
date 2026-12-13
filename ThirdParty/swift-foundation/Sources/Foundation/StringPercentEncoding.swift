// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2023 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// Adapted from swiftlang/swift-foundation, tag swift-6.4.3-RELEASE,
// `Sources/FoundationEssentials/URL/URLEncoder.swift` and the component masks of
// `Sources/FoundationEssentials/URL/URLParser.swift`. Changed by Nashi to use the
// Foundation module's CharacterSet and to process arrays of UTF-8 bytes.

extension CharacterSet {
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

        // String.md Y4: the host set also contains the delimiters of an IP
        // literal. The encoder decides where they can appear (E4).
        func contains(_ scalar: UInt32) -> Bool {
            if self == .host, let ascii = UInt8(exactly: scalar), ":[]".utf8.contains(ascii) {
                return true
            }
            return allowsUnescaped(scalar)
        }

        func allowsUnescaped(_ scalar: UInt32) -> Bool {
            guard scalar < 128 else {
                return false
            }
            let (high, low) = mask
            return scalar < 64 ? low >> scalar & 1 == 1 : high >> (scalar - 64) & 1 == 1
        }
    }
}

extension StringProtocol {
    /// URLEncoder of swiftlang/swift-foundation (FoundationEssentials/URL/URLEncoder.swift): each UTF-8
    /// byte outside the ASCII characters of the set is written as a percent sign and two
    /// capital hexadecimal digits. The path set also escapes a colon before the first slash,
    /// and the host set keeps the brackets around a host that is an IP literal.
    public func addingPercentEncoding(withAllowedCharacters allowedCharacters: CharacterSet) -> String? {
        let bytes = Array(String(self).utf8)
        var output: [UInt8] = []
        func write(_ byte: UInt8, allowed: Bool) {
            if allowed {
                output.append(byte)
            } else {
                let digits = Array("0123456789ABCDEF".utf8)
                output += [UInt8(ascii: "%"), digits[Int(byte >> 4)], digits[Int(byte & 0xF)]]
            }
        }
        var body = bytes[...]
        var closing: UInt8?
        let component = allowedCharacters.urlComponent
        switch component {
        case .path:
            while let byte = body.first, byte != UInt8(ascii: "/") {
                write(byte, allowed: byte != UInt8(ascii: ":") && CharacterSet.URLComponent.path.allowsUnescaped(UInt32(byte)))
                body = body.dropFirst()
            }
        case .host where bytes.count >= 2 && bytes.first == UInt8(ascii: "[") && bytes.last == UInt8(ascii: "]"):
            output.append(UInt8(ascii: "["))
            body = body.dropFirst().dropLast()
            closing = UInt8(ascii: "]")
            for byte in body {
                // The set of a future IP literal is the user set and the colon.
                write(byte, allowed: byte == UInt8(ascii: ":") || CharacterSet.URLComponent.host.allowsUnescaped(UInt32(byte)))
            }
            body = []
        default:
            break
        }
        for byte in body {
            let scalar = UInt32(byte)
            write(byte, allowed: byte < 0x80 && (component?.allowsUnescaped(scalar) ?? allowedCharacters.holds(scalar)))
        }
        if let closing {
            output.append(closing)
        }
        return String(decoding: output, as: UTF8.self)
    }

    /// URLEncoder.percentDecode of swift-foundation: every percent sign must begin two
    /// hexadecimal digits, and the decoded bytes must be UTF-8; otherwise nil.
    public var removingPercentEncoding: String? {
        let bytes = Array(String(self).utf8)
        func hex(_ byte: UInt8) -> UInt8? {
            switch byte {
            case UInt8(ascii: "0")...UInt8(ascii: "9"): return byte - UInt8(ascii: "0")
            case UInt8(ascii: "a")...UInt8(ascii: "f"): return byte - UInt8(ascii: "a") + 10
            case UInt8(ascii: "A")...UInt8(ascii: "F"): return byte - UInt8(ascii: "A") + 10
            default: return nil
            }
        }
        var output: [UInt8] = []
        var index = 0
        while index < bytes.count {
            guard bytes[index] == UInt8(ascii: "%") else {
                output.append(bytes[index])
                index += 1
                continue
            }
            guard index + 2 < bytes.count, let high = hex(bytes[index + 1]), let low = hex(bytes[index + 2]) else {
                return nil
            }
            output.append(high << 4 | low)
            index += 3
        }
        return String(validating: output, as: UTF8.self)
    }
}
