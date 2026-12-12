// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 1999-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The parser of the property lists of OpenStep and of strings files. Adapted from
// swiftlang/swift-corelibs-foundation at the tag swift-6.4.3-RELEASE: the functions of
// `Sources/CoreFoundation/CFOldStylePList.c`, and of `Sources/CoreFoundation/CFBuiltinConverters.c` the
// characters of the NeXTSTEP encoding that an octal escape names. Changed by Nashi: written in Swift; a
// missing semicolon is told by the error alone, without a line in the log; and equal strings are found
// in a dictionary. What the parser answers is in docs/spec/Foundation/PropertyList.md.

import FoundationEssentials

/// The characters of the bytes from 0x80 on, of which the last two stand for none.
private let nextStepCharacters: [UInt16] = [
    0x00A0, 0x00C0, 0x00C1, 0x00C2, 0x00C3, 0x00C4, 0x00C5, 0x00C7, 0x00C8, 0x00C9, 0x00CA, 0x00CB,
    0x00CC, 0x00CD, 0x00CE, 0x00CF, 0x00D0, 0x00D1, 0x00D2, 0x00D3, 0x00D4, 0x00D5, 0x00D6, 0x00D9,
    0x00DA, 0x00DB, 0x00DC, 0x00DD, 0x00DE, 0x00B5, 0x00D7, 0x00F7, 0x00A9, 0x00A1, 0x00A2, 0x00A3,
    0x2044, 0x00A5, 0x0192, 0x00A7, 0x00A4, 0x2019, 0x201C, 0x00AB, 0x2039, 0x203A, 0xFB01, 0xFB02,
    0x00AE, 0x2013, 0x2020, 0x2021, 0x00B7, 0x00A6, 0x00B6, 0x2022, 0x201A, 0x201E, 0x201D, 0x00BB,
    0x2026, 0x2030, 0x00AC, 0x00BF, 0x00B9, 0x02CB, 0x00B4, 0x02C6, 0x02DC, 0x00AF, 0x02D8, 0x02D9,
    0x00A8, 0x00B2, 0x02DA, 0x00B8, 0x00B3, 0x02DD, 0x02DB, 0x02C7, 0x2014, 0x00B1, 0x00BC, 0x00BD,
    0x00BE, 0x00E0, 0x00E1, 0x00E2, 0x00E3, 0x00E4, 0x00E5, 0x00E7, 0x00E8, 0x00E9, 0x00EA, 0x00EB,
    0x00EC, 0x00C6, 0x00ED, 0x00AA, 0x00EE, 0x00EF, 0x00F0, 0x00F1, 0x0141, 0x00D8, 0x0152, 0x00BA,
    0x00F2, 0x00F3, 0x00F4, 0x00F5, 0x00F6, 0x00E6, 0x00F9, 0x00FA, 0x00FB, 0x0131, 0x00FC, 0x00FD,
    0x0142, 0x00F8, 0x0153, 0x00DF, 0x00FE, 0x00FF, 0xFFFD, 0xFFFD
]

internal struct OldStylePropertyListParser {
    private static let maximumDepth = 512

    private let units: [UInt16]
    private var current = 0
    /// What went wrong last. A value that parses clears it, so an error is only told when it led to
    /// the failure of the whole.
    private var error: NSError?
    private let hasMutableLeaves: Bool
    private var strings: [ArraySlice<UInt16>: NSString] = [:]

    private init(_ units: [UInt16], options: UInt) {
        self.units = units
        hasMutableLeaves = options == PropertyListOption.mutableContainersAndLeaves
    }

    /// Text of nothing but white space and comments is an empty dictionary; a string with more after it
    /// is the first key of a strings file, a dictionary without braces.
    static func parse(_ units: [UInt16], options: UInt) throws(NSError) -> AnyObject {
        if units.isEmpty {
            throw corruptPropertyList("Conversion of string failed. The string is empty.")
        }
        var parser = OldStylePropertyListParser(units, options: options)
        guard parser.advance() != nil else {
            return NSMutableDictionary()
        }
        var result = parser.parseObject(isRequired: true, depth: 0)
        if result != nil && parser.advance() != nil {
            if result is NSString {
                parser.error = nil
                parser.current = 0
                result = parser.parseEntries(depth: 0)
            } else {
                result = nil
                parser.fail("Junk after plist at line \(parser.line)")
            }
        }
        guard let result else {
            throw parser.error ?? corruptPropertyList("Unknown error parsing property list around line \(parser.line)")
        }
        return result
    }

    /// Sets the error, for a parser that then answers nil.
    private mutating func fail(_ text: String) {
        error = corruptPropertyList(text)
    }

    private var line: Int {
        var line = 1
        var previous: UInt16 = 0
        for unit in units[..<current] {
            if unit == 0x0D || (unit == 0x0A && previous != 0x0D) {
                line += 1
            }
            previous = unit
        }
        return line
    }

    // MARK: White space

    /// Moves past white space and comments to the next character, or to the end and answers nil. A
    /// block comment without an end goes to the end.
    private mutating func advance() -> UInt16? {
        while current < units.count {
            let unit = units[current]
            switch unit {
            case 0x09...0x0D, 0x20, 0x2028, 0x2029:
                current += 1
            case 0x2F where current + 1 < units.count && units[current + 1] == 0x2F:
                current += 2
                while current < units.count, ![0x0A, 0x0D, 0x2028, 0x2029].contains(units[current]) {
                    current += 1
                }
            case 0x2F where current + 1 < units.count && units[current + 1] == 0x2A:
                current += 2
                while current < units.count && !units[current...].starts(with: [0x2A, 0x2F]) {
                    current += 1
                }
                current = min(current + 2, units.count)
            default:
                return unit
            }
        }
        return nil
    }

    // MARK: Strings

    private static func isWordCharacter(_ unit: UInt16) -> Bool {
        switch unit {
        case 0x61...0x7A, 0x41...0x5A, 0x30...0x39: return true
        default: return Array("_$/:.-".utf16).contains(unit)
        }
    }

    private static func isQuote(_ unit: UInt16) -> Bool {
        unit == 0x22 || unit == 0x27
    }

    private static func digitValue(_ unit: UInt16) -> UInt16? {
        switch unit {
        case 0x30...0x39: return unit - 0x30
        case 0x61...0x66: return unit - 0x61 + 10
        case 0x41...0x46: return unit - 0x41 + 10
        default: return nil
        }
    }

    /// Equal strings are one object, unless they are mutable.
    private mutating func string(_ text: ArraySlice<UInt16>) -> NSString {
        if hasMutableLeaves {
            return makeMutableString(Array(text))
        }
        if let string = strings[text] {
            return string
        }
        let string = NSString(characters: Array(text), length: text.count)
        strings[text] = string
        return string
    }

    /// The character an escape stands for, from after the backslash.
    private mutating func parseEscape() -> UInt16 {
        let unit = units[current]
        current += 1
        switch unit {
        case 0x30...0x37:
            var byte = UInt8(unit - 0x30)
            for _ in 0..<2 {
                guard current < units.count, (0x30...0x37).contains(units[current]) else {
                    break
                }
                byte = byte << 3 &+ UInt8(units[current] - 0x30)
                current += 1
            }
            let character = byte < 0x80 ? UInt16(byte) : nextStepCharacters[Int(byte - 0x80)]
            guard character != 0xFFFD else {
                fail("Unable to convert octet-stream while parsing plist")
                return 0
            }
            return character
        case UInt16(UInt8(ascii: "U")):
            var value: UInt16 = 0
            for _ in 0..<4 {
                guard current < units.count, let digit = OldStylePropertyListParser.digitValue(units[current]) else {
                    break
                }
                value = value << 4 + digit
                current += 1
            }
            return value
        case UInt16(UInt8(ascii: "a")): return 0x07
        case UInt16(UInt8(ascii: "b")): return 0x08
        case UInt16(UInt8(ascii: "f")): return 0x0C
        case UInt16(UInt8(ascii: "n")): return 0x0A
        case UInt16(UInt8(ascii: "r")): return 0x0D
        case UInt16(UInt8(ascii: "t")): return 0x09
        case UInt16(UInt8(ascii: "v")): return 0x0B
        default: return unit
        }
    }

    /// From after the quote that begins the string.
    private mutating func parseQuotedString(_ quote: UInt16) -> NSString? {
        let beginning = current
        var start = current
        var text: [UInt16] = []
        while current < units.count && units[current] != quote {
            guard units[current] == UInt16(UInt8(ascii: "\\")) else {
                current += 1
                continue
            }
            text.append(contentsOf: units[start..<current])
            current += 1
            guard current < units.count else {
                fail("Unterminated backslash sequence on line \(line)")
                return nil
            }
            text.append(parseEscape())
            start = current
        }
        guard current < units.count else {
            current = beginning
            fail("Unterminated quoted string starting on line \(line)")
            return nil
        }
        text.append(contentsOf: units[start..<current])
        current += 1
        error = nil
        return string(text[...])
    }

    private mutating func parseWord() -> NSString {
        let start = current
        while current < units.count && OldStylePropertyListParser.isWordCharacter(units[current]) {
            current += 1
        }
        return string(units[start..<current])
    }

    /// A string that is a key, or nil without an error when none is here.
    private mutating func parseKey() -> NSString? {
        guard let unit = advance() else {
            return nil
        }
        if OldStylePropertyListParser.isQuote(unit) {
            current += 1
            return parseQuotedString(unit)
        }
        return OldStylePropertyListParser.isWordCharacter(unit) ? parseWord() : nil
    }

    // MARK: Objects

    /// Nil when no object is here, with an error when one is required.
    private mutating func parseObject(isRequired: Bool, depth: Int) -> AnyObject? {
        if depth > OldStylePropertyListParser.maximumDepth {
            fail("Too many nested arrays or dictionaries at line \(line)")
            return nil
        }
        guard let unit = advance() else {
            if isRequired {
                fail("Unexpected EOF while parsing plist")
            }
            return nil
        }
        if OldStylePropertyListParser.isWordCharacter(unit) {
            return parseWord()
        }
        current += 1
        switch unit {
        case UInt16(UInt8(ascii: "{")): return parseDictionary(depth: depth)
        case UInt16(UInt8(ascii: "(")): return parseArray(depth: depth)
        case UInt16(UInt8(ascii: "<")): return parseData()
        case _ where OldStylePropertyListParser.isQuote(unit): return parseQuotedString(unit)
        default:
            current -= 1
            if isRequired {
                fail("Unexpected character '0x\(String(unit, radix: 16))' at line \(line)")
            }
            return nil
        }
    }

    private mutating func parseArray(depth: Int) -> AnyObject? {
        let array = NSMutableArray()
        var element = parseObject(isRequired: false, depth: depth + 1)
        while let object = element {
            array.add(object)
            guard let unit = advance() else {
                fail("Expected ',' for array at line \(line)")
                return nil
            }
            guard unit == UInt16(UInt8(ascii: ",")) else {
                break
            }
            current += 1
            element = parseObject(isRequired: false, depth: depth + 1)
        }
        guard advance() == UInt16(UInt8(ascii: ")")) else {
            fail("Expected terminating ')' for array at line \(line)")
            return nil
        }
        error = nil
        current += 1
        return array
    }

    private mutating func parseDictionary(depth: Int) -> AnyObject? {
        guard let dictionary = parseEntries(depth: depth) else {
            return nil
        }
        guard advance() == UInt16(UInt8(ascii: "}")) else {
            fail("Expected terminating '}' for dictionary at line \(line)")
            return nil
        }
        current += 1
        return dictionary
    }

    /// Entries up to where no key begins. A key alone is its own value.
    private mutating func parseEntries(depth: Int) -> AnyObject? {
        let dictionary = NSMutableDictionary()
        while let key = parseKey() {
            var value: AnyObject = key
            switch advance() {
            case nil:
                fail("Missing ';' on line \(line)")
                return nil
            case UInt16(UInt8(ascii: ";")):
                break
            case UInt16(UInt8(ascii: "=")):
                current += 1
                guard let object = parseObject(isRequired: true, depth: depth + 1) else {
                    return nil
                }
                value = object
            default:
                fail("Expected ';' or '=' after key at line \(line)")
                return nil
            }
            setRetainingKey(dictionary, key, value)
            guard advance() == UInt16(UInt8(ascii: ";")) else {
                fail("Missing ';' on line \(line)")
                return nil
            }
            current += 1
        }
        error = nil
        return dictionary
    }

    /// Pairs of hexadecimal digits with white space between pairs, up to `>`. Of a character only the
    /// low byte is looked at for a digit.
    private mutating func parseData() -> AnyObject? {
        let data = NSMutableData()
        var bytes: [UInt8] = []
        while current < units.count, units[current] != UInt16(UInt8(ascii: ">")) {
            let unit = units[current]
            if let high = OldStylePropertyListParser.digitValue(unit & 0xFF) {
                current += 1
                guard current < units.count, let low = OldStylePropertyListParser.digitValue(units[current] & 0xFF) else {
                    fail("Malformed data byte group at line \(line); uneven length")
                    return nil
                }
                bytes.append(UInt8(high << 4 + low))
                current += 1
            } else if [0x20, 0x0A, 0x09, 0x0D, 0x2028, 0x2029].contains(unit) {
                current += 1
            } else {
                fail("Malformed data byte group at line \(line); invalid hex")
                return nil
            }
        }
        guard current < units.count else {
            fail("Expected terminating '>' for data at line \(line)")
            return nil
        }
        error = nil
        current += 1
        data.append(bytes, length: bytes.count)
        return data
    }
}
