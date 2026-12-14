// SPDX-License-Identifier: Apache-2.0
// Syntax, object classes, and error positions are recorded in docs/spec/Foundation/JSONSerialization.md.

import FoundationEssentials

struct JSONSerializationReader {
    let bytes: [UInt8]
    let options: JSONSerialization.ReadingOptions
    private var index = 0

    private var current: UInt8? { index < bytes.count ? bytes[index] : nil }
    private var json5: Bool { options.contains(.json5Allowed) }
    private var mutable: Bool { options.contains(.mutableContainers) }

    init(_ data: Data, options: JSONSerialization.ReadingOptions) throws {
        self.options = options
        let (encoding, skip) = Self.encoding(Array(data.prefix(4)))
        let payload = data.dropFirst(skip)
        if encoding == .utf8 {
            bytes = Array(payload)
        } else {
            guard let decoded = String(data: payload, encoding: encoding) else {
                throw Self.error("Unable to convert data to a string using the detected encoding. The data may be corrupt.")
            }
            bytes = Array(decoded.utf8)
        }
    }

    private static func encoding(_ prefix: [UInt8]) -> (String.Encoding, Int) {
        if prefix.starts(with: [0, 0, 0xFE, 0xFF]) { return (.utf32BigEndian, 4) }
        // U14 records a top-level error when the little-endian marks overlap.
        if prefix.starts(with: [0xFF, 0xFE]) { return (.utf16LittleEndian, 2) }
        if prefix.starts(with: [0xFE, 0xFF]) { return (.utf16BigEndian, 2) }
        if prefix.starts(with: [0xEF, 0xBB, 0xBF]) { return (.utf8, 3) }
        if prefix.count == 4 {
            if prefix[0...2].allSatisfy({ $0 == 0 }) { return (.utf32BigEndian, 0) }
            if prefix[1...3].allSatisfy({ $0 == 0 }) { return (.utf32LittleEndian, 0) }
        }
        if prefix.count >= 2 {
            if prefix[0] == 0 { return (.utf16BigEndian, 0) }
            if prefix[1] == 0 { return (.utf16LittleEndian, 0) }
        }
        return (.utf8, 0)
    }

    mutating func read() throws -> AnyObject {
        try whitespace()
        let result: AnyObject
        if options.contains(.topLevelDictionaryAssumed) {
            result = try object(depth: 1, braced: take(123))
        } else {
            if bytes.isEmpty { throw Self.error("Unable to parse empty data.") }
            guard current == 91 || current == 123 || options.contains(.fragmentsAllowed) else {
                throw error("JSON text did not start with array or object and option to allow fragments not set.")
            }
            result = try value(depth: 1)
        }
        try whitespace()
        guard current == nil else { throw error("Garbage at end") }
        return result
    }

    private static func error(_ message: String) -> NSError {
        NSError(domain: NSCocoaErrorDomain, code: 3840, userInfo: [NSDebugDescriptionErrorKey: message])
    }

    private func error(_ message: String, at position: Int? = nil) -> NSError {
        let position = position ?? index
        var line = 1
        var column = 0
        var previous: UInt8?
        for byte in bytes.prefix(position) {
            if byte == 13 || byte == 10 {
                if byte != 10 || previous != 13 { line += 1 }
                column = 0
            } else {
                column += 1
            }
            previous = byte
        }
        return NSError(domain: NSCocoaErrorDomain, code: 3840, userInfo: [
            NSDebugDescriptionErrorKey: "\(message) around line \(line), column \(column).",
            "NSJSONSerializationErrorIndex": NSNumber(value: position),
        ])
    }

    @discardableResult
    private mutating func take(_ byte: UInt8) -> Bool {
        guard current == byte else { return false }
        index += 1
        return true
    }

    private mutating func whitespace() throws {
        while let byte = current {
            switch byte {
            case 9, 10, 13, 32,
                 11 where json5, 12 where json5:
                index += 1
            default:
                guard json5 else { return }
                if bytes[index...].starts(with: [47, 47]) {
                    index += 2
                    while let byte = current, byte != 10, byte != 13 { index += 1 }
                } else if bytes[index...].starts(with: [47, 42]) {
                    index += 2
                    while current != nil, !bytes[index...].starts(with: [42, 47]) { index += 1 }
                    guard current != nil else { throw error("Unterminated block comment") }
                    index += 2
                } else if let (scalar, length) = scalar(at: index),
                          scalar.value == 0xFEFF || scalar.properties.isWhitespace {
                    index += length
                } else {
                    return
                }
            }
        }
    }

    private mutating func value(depth: Int) throws -> AnyObject {
        try whitespace()
        guard let byte = current else { throw error("Unexpected end of file during JSON parse.") }
        switch byte {
        case 91:
            index += 1
            return try array(depth: depth)
        case 123:
            index += 1
            return try object(depth: depth, braced: true)
        case 34,
             39 where json5:
            return try string() as NSString
        case 110:
            try literal("null")
            return NSNull()
        case 116:
            try literal("true")
            return NSNumber(value: true)
        case 102:
            try literal("false")
            return NSNumber(value: false)
        case 45, 48...57,
             43 where json5, 46 where json5, 73 where json5, 78 where json5:
            return try number()
        default:
            throw error("Invalid value")
        }
    }

    private mutating func literal(_ word: String) throws {
        let start = index
        for byte in word.utf8 {
            guard take(byte) else { throw error("Something looked like a '\(word)' but wasn't", at: start) }
        }
    }

    private mutating func array(depth: Int) throws -> NSArray {
        guard depth <= 512 else { throw error("Too many nested arrays or dictionaries") }
        var values: [AnyObject] = []
        while true {
            let beforeWhitespace = index
            try whitespace()
            if take(93) { break }
            if current == nil {
                if index != beforeWhitespace { throw error("Unexpected end of file") }
                throw error("Unexpected end of file during JSON parse.", at: index - 1)
            }
            values.append(try value(depth: depth + 1))
            try whitespace()
            if take(93) { break }
            guard current != nil else { throw error("Unexpected end of file") }
            guard take(44) else { throw error("Badly formed array") }
        }
        return mutable ? NSMutableArray(array: values) : NSArray(array: values)
    }

    private mutating func object(depth: Int, braced: Bool) throws -> NSDictionary {
        guard depth <= 512 else { throw error("Too many nested arrays or dictionaries") }
        let result = NSMutableDictionary()
        try whitespace()
        while !(braced ? take(125) : current == nil) {
            guard current != nil else { throw error("Unexpected end of file") }
            let key: String
            if current == 34 || (json5 && current == 39) {
                key = try string()
            } else if json5 {
                key = try identifier()
            } else {
                throw error("No string key for value in object")
            }
            try whitespace()
            guard take(58) else { throw error("No value for key in object") }
            let member = try value(depth: depth + 1)
            let keyObject = key as NSString
            if result.object(forKey: keyObject) == nil { result.setObject(member, forKey: keyObject) }
            try whitespace()
            if braced, take(125) { break }
            if current == nil {
                if braced { throw error("Unexpected end of file") }
                break
            }
            guard take(44) else { throw error("Badly formed object") }
            try whitespace()
        }
        return mutable ? result : NSDictionary(dictionary: result)
    }

    private func scalar(at offset: Int) -> (Unicode.Scalar, Int)? {
        guard offset < bytes.count else { return nil }
        let lead = bytes[offset]
        let length = lead < 0x80 ? 1 : lead < 0xE0 ? 2 : lead < 0xF0 ? 3 : 4
        guard length <= bytes.count - offset,
              let text = String(validating: bytes[offset..<(offset + length)], as: UTF8.self),
              let scalar = text.unicodeScalars.first else { return nil }
        return (scalar, length)
    }

    private mutating func identifier() throws -> String {
        let start = index
        var key = ""
        while current != nil {
            let escape = current == 92
            let scalar: Unicode.Scalar
            let length: Int
            if escape {
                index += 1
                guard take(117) else { throw error("No string key for value in object", at: start) }
                scalar = try unicodeEscape(at: index - 2)
                length = 0
            } else if let decoded = self.scalar(at: index) {
                (scalar, length) = decoded
            } else {
                break
            }
            let properties = scalar.properties
            let valid = scalar == "$" || scalar == "_" || (key.isEmpty
                ? properties.isIDStart
                : properties.isIDContinue || scalar.value == 0x200C || scalar.value == 0x200D)
            if !valid {
                if escape { throw error("No string key for value in object", at: start) }
                break
            }
            key.unicodeScalars.append(scalar)
            index += length
        }
        guard !key.isEmpty else { throw error("No string key for value in object", at: start) }
        return key
    }

    private mutating func string() throws -> String {
        let start = index
        let quote = current!
        index += 1
        var decoded = ""
        while let byte = current {
            if take(quote) { return decoded }
            if take(92) {
                decoded.unicodeScalars.append(try escape(at: index - 1))
            } else {
                guard byte >= 32 || (json5 && byte != 10 && byte != 13) else {
                    throw error("Unescaped control character")
                }
                guard let (scalar, length) = scalar(at: index) else {
                    throw error("Unable to convert data to string", at: start)
                }
                decoded.unicodeScalars.append(scalar)
                index += length
            }
        }
        throw error("Unterminated string", at: start)
    }

    private mutating func escape(at start: Int) throws -> Unicode.Scalar {
        guard let byte = current else { throw error("Unterminated string", at: start) }
        index += 1
        switch byte {
        case 34, 47, 92: return Unicode.Scalar(byte)
        case 98: return "\u{8}"
        case 102: return "\u{C}"
        case 110: return "\n"
        case 114: return "\r"
        case 116: return "\t"
        case 117: return try unicodeEscape(at: start)
        case 48 where json5 && !isDigit(current): return "\0"
        case 118 where json5: return "\u{B}"
        case 120 where json5: return Unicode.Scalar(try hex(2))!
        case 10 where json5: return "\n"
        case 13 where json5:
            take(10)
            return "\n"
        default:
            if json5, !isDigit(byte), let (scalar, length) = scalar(at: index - 1) {
                index += length - 1
                return scalar
            }
            throw error("Invalid escape sequence", at: start)
        }
    }

    private mutating func unicodeEscape(at start: Int) throws -> Unicode.Scalar {
        var code = try hex(4)
        if isHighSurrogate(code) {
            guard take(92), take(117) else {
                throw error("Unexpected end of file during string parse (expected low-surrogate code point but did not find one).", at: start)
            }
            let low = try hex(4)
            guard isLowSurrogate(low) else { throw error("Invalid surrogate pair in unicode escape sequence", at: start) }
            code = scalarOfPair(code, low)
        }
        guard let scalar = Unicode.Scalar(code) else {
            throw error("Unable to convert hex escape sequence (no high character) to UTF8-encoded character.", at: start)
        }
        return scalar
    }

    private mutating func hex(_ count: Int) throws -> UInt32 {
        var result: UInt32 = 0
        for _ in 0..<count {
            guard let byte = current, let digit = hexDigit(byte) else {
                throw error("Invalid hex digit in unicode escape sequence")
            }
            result = result * 16 + digit
            index += 1
        }
        return result
    }

    private func hexDigit(_ byte: UInt8) -> UInt32? {
        switch byte {
        case 48...57: return UInt32(byte - 48)
        case 65...70: return UInt32(byte - 55)
        case 97...102: return UInt32(byte - 87)
        default: return nil
        }
    }

    private func isDigit(_ byte: UInt8?) -> Bool {
        byte.map { (48...57).contains($0) } ?? false
    }

    private mutating func digits() {
        while isDigit(current) { index += 1 }
    }

    private mutating func number() throws -> NSNumber {
        let start = index
        let negative = take(45)
        if json5 {
            if !negative { take(43) }
            if current == 73 {
                try literal("Infinity")
                return NSNumber(value: negative ? -Double.infinity : Double.infinity)
            }
            if current == 78 {
                try literal("NaN")
                return NSNumber(value: negative ? -Double.nan : Double.nan)
            }
            if bytes[index...].starts(with: [48, 120]) || bytes[index...].starts(with: [48, 88]) {
                index += 2
                return try hexadecimalNumber(negative: negative)
            }
        }
        let mantissaStart = index
        if take(48) {
            if isDigit(current) { throw error("Number with leading zero") }
        } else if isDigit(current) {
            digits()
        } else if !json5 || current != 46 {
            throw error(negative ? "Number with minus sign but no digits" : "Invalid value")
        }
        var integral = true
        var trailingPoint = false
        if take(46) {
            let hasFraction = isDigit(current)
            if !hasFraction && !json5 { throw error("Number with decimal point but no additional digits") }
            trailingPoint = !hasFraction && index > mantissaStart + 1
            integral = trailingPoint
            digits()
        }
        if take(101) || take(69) {
            integral = false
            if current == nil { throw error("Number with exponent followed by EoF", at: index - 1) }
            let signed = take(43) || take(45)
            guard isDigit(current) else {
                throw error(signed ? "Number with '+' or '-' but no additional digits" : "Number with exponent but no digits")
            }
            digits()
        }
        let end = integral && trailingPoint ? index - 1 : index
        let token = String(decoding: bytes[start..<end], as: UTF8.self)
        if integral {
            if let signed = Int64(token) { return NSNumber(value: signed) }
            if let unsigned = UInt64(token) { return NSNumber(value: unsigned) }
            if let decimal = Decimal(string: token) { return NSDecimalNumber(decimal: decimal) }
        }
        guard let double = Double(token), double.isFinite else { throw error("Number wound up as NaN", at: start) }
        return NSNumber(value: double)
    }

    private mutating func hexadecimalNumber(negative: Bool) throws -> NSNumber {
        let start = index
        while let byte = current, hexDigit(byte) != nil { index += 1 }
        guard index > start else { throw error("Invalid value") }
        let token = String(decoding: bytes[start..<index], as: UTF8.self)
        if negative, let signed = Int64("-" + token, radix: 16) { return NSNumber(value: signed) }
        if !negative, let unsigned = UInt64(token, radix: 16) { return NSNumber(value: unsigned) }
        if let double = Double((negative ? "-0x" : "0x") + token + "p0"), double.isFinite {
            return NSNumber(value: double)
        }
        throw error("Number wound up as NaN", at: start)
    }
}
