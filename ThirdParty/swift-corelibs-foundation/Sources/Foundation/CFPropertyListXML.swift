// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 1999-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The parser of XML property lists. Adapted from swiftlang/swift-corelibs-foundation at the tag
// swift-6.4.3-RELEASE: the functions from `lineNumber` to `parseXMLPropertyList` of
// `Sources/CoreFoundation/CFPropertyList.c`, and of a real `__CFStringScanDouble` of
// `Sources/CoreFoundation/CFStringScanner.c` with `__CFIsWhitespace` of
// `Sources/CoreFoundation/include/ForFoundationOnly.h`. Changed by Nashi: written in Swift; a parser
// that fails with an error throws it, and one that fails without answers nil; there are no key paths
// and no types to leave out; and strings of the same bytes are found in a dictionary. What the parser
// answers is in docs/spec/Foundation/PropertyList.md.

import FoundationEssentials

/// Sets the value of a key as `setObject:forKey:` does, with the key itself where that copies it
/// (NSDictionary.m): the keys of a property list read with mutable leaves are mutable strings.
@_silgen_name("_NashiDictionarySetRetainingKey")
internal func setRetainingKey(_ dictionary: NSMutableDictionary, _ key: AnyObject, _ value: AnyObject)

private enum Tag: String {
    case plist, array, dict, key, string, data, date, real, integer
    case yes = "true"
    case no = "false"
}

private let lessThan = UInt8(ascii: "<"), greaterThan = UInt8(ascii: ">"), slash = UInt8(ascii: "/")
private let hyphen = UInt8(ascii: "-"), exclamation = UInt8(ascii: "!"), question = UInt8(ascii: "?")

internal struct PropertyListXMLParser {
    private let bytes: ArraySlice<UInt8>
    private let end: Int
    private var current: Int
    private let mutability: UInt
    private var strings: [ArraySlice<UInt8>: NSString] = [:]

    private init(_ bytes: ArraySlice<UInt8>, mutability: UInt) {
        self.bytes = bytes
        current = bytes.startIndex
        end = bytes.endIndex
        self.mutability = mutability
    }

    /// The first object of the text: what comes after it is not looked at. Nil when the text ends
    /// inside a tag, which the parser has no error for.
    static func parse(_ bytes: ArraySlice<UInt8>, mutability: UInt) throws(NSError) -> AnyObject? {
        var parser = PropertyListXMLParser(bytes, mutability: mutability)
        return try parser.parse()
    }

    private var hasMutableLeaves: Bool {
        mutability == PropertyListOption.mutableContainersAndLeaves
    }

    // MARK: Places

    /// Line feeds, carriage returns and the two together end a line.
    private var line: Int {
        var line = 1
        var previous: UInt8 = 0
        for byte in bytes[..<min(current, end)] {
            if byte == 0x0D || (byte == 0x0A && previous != 0x0D) {
                line += 1
            }
            previous = byte
        }
        return line
    }

    private func unexpectedEnd() -> NSError {
        corruptPropertyList("Encountered unexpected EOF")
    }

    private func name(_ byte: UInt8) -> Character {
        Character(Unicode.Scalar(byte))
    }

    private func follows(_ text: String, at index: Int) -> Bool {
        bytes[index...].starts(with: text.utf8)
    }

    private mutating func skipWhitespace() {
        while current < end, [0x20, 0x09, 0x0A, 0x0D].contains(bytes[current]) {
            current += 1
        }
    }

    // MARK: What is skipped

    /// From after the hyphens that begin the comment.
    private mutating func skipComment() throws(NSError) {
        var index = current
        while index < end - 3 {
            if follows("-->", at: index) {
                current = index + 3
                return
            }
            index += 1
        }
        throw corruptPropertyList("Unterminated comment started on line \(line)")
    }

    private mutating func skipProcessingInstruction() throws(NSError) {
        var index = current
        while index < end - 2 {
            if follows("?>", at: index) {
                current = index + 2
                return
            }
            index += 1
        }
        throw corruptPropertyList("Encountered unexpected EOF while parsing the processing instruction begun on line \(line)")
    }

    /// From after `<!`. A document type with declarations of its own is an error.
    private mutating func skipDocumentType() throws(NSError) {
        guard follows("DOCTYPE", at: min(current, end)) else {
            throw corruptPropertyList("Malformed DTD on line \(line)")
        }
        current += 7
        skipWhitespace()
        while current < end && bytes[current] != UInt8(ascii: "[") {
            current += 1
            if bytes[current - 1] == greaterThan {
                return
            }
        }
        guard current < end else {
            throw corruptPropertyList("Encountered unexpected EOF while parsing DTD")
        }
        throw corruptPropertyList("Encountered unexpected character [ on line \(line) while parsing DTD")
    }

    // MARK: Elements

    private mutating func parse() throws(NSError) -> AnyObject? {
        while current < end {
            skipWhitespace()
            guard current + 1 < end else {
                throw corruptPropertyList("No XML content found")
            }
            guard bytes[current] == lessThan else {
                throw corruptPropertyList("Unexpected character \(name(bytes[current])) at line \(line)")
            }
            current += 1
            if bytes[current] == exclamation {
                current += 1
                if current + 1 < end && follows("--", at: current) {
                    // One character after the hyphens is not looked at.
                    current += 3
                    try skipComment()
                } else {
                    try skipDocumentType()
                }
            } else if bytes[current] == question {
                current += 1
                try skipProcessingInstruction()
            } else {
                return try parseElement(depth: 0)?.object
            }
        }
        throw unexpectedEnd()
    }

    private typealias Element = (object: AnyObject, isKey: Bool)

    /// The next element inside another, or nil at a close tag or the end.
    private mutating func parseContent(depth: Int) throws(NSError) -> Element? {
        if depth > propertyListMaximumDepth {
            throw corruptPropertyList("Too many nested arrays or dictionaries, failing on line \(line)")
        }
        while current < end {
            skipWhitespace()
            guard current < end else {
                throw unexpectedEnd()
            }
            guard bytes[current] == lessThan else {
                throw corruptPropertyList("Encountered unexpected character \(name(bytes[current])) on line \(line) while looking for open tag")
            }
            current += 1
            guard current < end else {
                throw unexpectedEnd()
            }
            switch bytes[current] {
            case question:
                try skipProcessingInstruction()
            case exclamation:
                guard current + 2 < end, follows("--", at: current + 1) else {
                    throw unexpectedEnd()
                }
                current += 3
                try skipComment()
            case slash:
                current -= 1
                return nil
            default:
                return try parseElement(depth: depth)
            }
        }
        return nil
    }

    private mutating func passCloseTag(_ tag: Tag) throws(NSError) {
        guard end - current >= tag.rawValue.utf8.count + 3 else {
            throw unexpectedEnd()
        }
        for expected in [lessThan, slash] {
            if bytes[current] != expected {
                throw corruptPropertyList("Encountered unexpected character \(name(bytes[current])) on line \(line) while looking for close tag")
            }
            current += 1
        }
        guard follows(tag.rawValue, at: current) else {
            throw corruptPropertyList("Close tag on line \(line) does not match open tag \(tag.rawValue)")
        }
        current += tag.rawValue.utf8.count
        skipWhitespace()
        guard current < end else {
            throw unexpectedEnd()
        }
        guard bytes[current] == greaterThan else {
            throw corruptPropertyList("Encountered unexpected character \(name(bytes[current])) on line \(line) while looking for close tag")
        }
        current += 1
    }

    /// From after the `<` of an open tag. Nil when the text ends inside the tag.
    private mutating func parseElement(depth: Int) throws(NSError) -> Element? {
        let start = current
        guard let close = bytes[start...].firstIndex(of: greaterThan) else {
            current = end
            return nil
        }
        let isEmpty = bytes[close - 1] == slash
        let space = bytes[start..<close].firstIndex { [0x20, 0x09, 0x0A, 0x0D].contains($0) }
        let marker = bytes[start..<(space ?? (isEmpty ? close - 1 : close))]
        if marker.isEmpty {
            throw corruptPropertyList("Malformed tag on line \(line)")
        }
        current = close + 1
        guard let tag = String(validating: marker, as: UTF8.self).flatMap(Tag.init(rawValue:)) else {
            current = start
            throw corruptPropertyList("Encountered unknown tag \(String(validating: marker, as: UTF8.self) ?? "<unknown>") on line \(line)")
        }
        return try parse(tag, isEmpty: isEmpty, depth: depth).map { ($0, tag == .key) }
    }

    private mutating func parse(_ tag: Tag, isEmpty: Bool, depth: Int) throws(NSError) -> AnyObject? {
        switch tag {
        case .plist:
            guard !isEmpty else {
                throw corruptPropertyList("Encountered empty plist tag")
            }
            return try parsePropertyList(depth: depth)
        case .array:
            guard isEmpty else {
                return try parseArray(depth: depth + 1)
            }
            return mutability == 0 ? NSArray() : NSMutableArray()
        case .dict:
            guard isEmpty else {
                return try parseDictionary(depth: depth + 1)
            }
            return mutability == 0 ? NSDictionary() : NSMutableDictionary()
        case .key, .string:
            guard !isEmpty else {
                return hasMutableLeaves ? NSMutableString() : NSString()
            }
            let text = try parseText()
            try passCloseTag(tag)
            return text
        case .yes, .no:
            if !isEmpty {
                do {
                    try passCloseTag(tag)
                } catch {
                    throw corruptPropertyList("Encountered non-empty <\(tag.rawValue)> on line \(line)")
                }
            }
            return NSNumber(value: tag == .yes)
        case .data, .date, .real, .integer:
            guard !isEmpty else {
                throw corruptPropertyList("Encountered empty <\(tag.rawValue)> on line \(line)")
            }
            switch tag {
            case .data: return try parseData()
            case .date: return try parseDate()
            case .real: return try parseReal()
            default: return try parseInteger()
            }
        }
    }

    private mutating func parsePropertyList(depth: Int) throws(NSError) -> AnyObject {
        guard let content = try parseContent(depth: depth) else {
            throw corruptPropertyList("Encountered empty plist tag")
        }
        let after = current
        if try parseContent(depth: depth) != nil {
            current = after
            throw corruptPropertyList("Encountered unexpected element at line \(line) (plist can only include one object)")
        }
        try passCloseTag(.plist)
        return content.object
    }

    // MARK: Containers

    /// Mutable whatever the options say.
    private mutating func parseArray(depth: Int) throws(NSError) -> AnyObject {
        let array = NSMutableArray()
        while let element = try parseContent(depth: depth) {
            array.add(element.object)
        }
        try passCloseTag(.array)
        return array
    }

    /// Mutable, whatever the options say, when it has entries; one whose single key is `CF$UID` and
    /// whose value is a number is the reference a keyed archive holds.
    private mutating func parseDictionary(depth: Int) throws(NSError) -> AnyObject {
        let dictionary = NSMutableDictionary()
        while let key = try parseContent(depth: depth) {
            guard key.isKey else {
                throw corruptPropertyList("Found non-key inside <dict> at line \(line)")
            }
            guard let value = try parseContent(depth: depth) else {
                throw corruptPropertyList("Value missing for key inside <dict> at line \(line)")
            }
            setRetainingKey(dictionary, key.object, value.object)
        }
        try passCloseTag(.dict)
        if dictionary.count == 0 && mutability == 0 {
            return NSDictionary()
        }
        if dictionary.count == 1, let value = dictionary.object(forKey: "CF$UID"),
           case .number(let number) = PropertyListKind(value as AnyObject) {
            return KeyedArchiverUID(UInt32(truncatingIfNeeded: number.int64Value))
        }
        return dictionary
    }

    // MARK: Strings

    private mutating func parseText() throws(NSError) -> NSString {
        var start = current
        // What came before `start`, once something in it was not written as itself.
        var text: [UInt8]?
        while current < end {
            let byte = bytes[current]
            if byte == lessThan {
                if current + 1 >= end || bytes[current + 1] != exclamation {
                    break
                }
                text = text ?? []
                text?.append(contentsOf: bytes[start..<current])
                text?.append(contentsOf: try parseCharacterData())
                start = current
            } else if byte == UInt8(ascii: "&") {
                text = text ?? []
                text?.append(contentsOf: bytes[start..<current])
                text?.append(contentsOf: try parseReference())
                start = current
            } else {
                current += 1
            }
        }
        let rest = bytes[start..<current]
        return try string(text.map { ($0 + rest)[...] } ?? rest)
    }

    /// Strings of the same bytes are one object, unless they are mutable.
    private mutating func string(_ text: ArraySlice<UInt8>) throws(NSError) -> NSString {
        if !hasMutableLeaves, let string = strings[text] {
            return string
        }
        guard let units = text.withUnsafeBytes({ decodeText($0, .utf8) }) else {
            throw corruptPropertyList("Unable to convert string to correct encoding")
        }
        if hasMutableLeaves {
            return makeMutableString(units)
        }
        let string = NSString(characters: units, length: units.count)
        strings[text] = string
        return string
    }

    private mutating func parseCharacterData() throws(NSError) -> ArraySlice<UInt8> {
        let opening = "<![CDATA["
        guard end - current >= opening.utf8.count else {
            throw unexpectedEnd()
        }
        guard follows(opening, at: current) else {
            throw corruptPropertyList("Encountered improper CDATA opening at line \(line)")
        }
        current += opening.utf8.count
        var index = current
        while index < end - 2 {
            if follows("]]>", at: index) {
                let content = bytes[current..<index]
                current = index + 3
                return content
            }
            index += 1
        }
        throw corruptPropertyList("Could not find end of CDATA started on line \(line)")
    }

    private mutating func parseReference() throws(NSError) -> [UInt8] {
        current += 1
        guard current < end else {
            throw unexpectedEnd()
        }
        if bytes[current] == UInt8(ascii: "#") {
            return try parseCharacterReference()
        }
        if bytes[current] == UInt8(ascii: "a") && end - current < 4 {
            throw unexpectedEnd()
        }
        for (entity, character) in [("lt;", "<"), ("gt;", ">"), ("amp;", "&"), ("apos;", "'"), ("quot;", "\"")]
        where follows(entity, at: current) {
            current += entity.utf8.count
            return Array(character.utf8)
        }
        throw corruptPropertyList("Encountered unknown ampersand-escape sequence at line \(line)")
    }

    private mutating func parseCharacterReference() throws(NSError) -> [UInt8] {
        guard end - current >= 4 else {
            throw unexpectedEnd()
        }
        current += 1
        let isHexadecimal = bytes[current] == UInt8(ascii: "x")
        if isHexadecimal {
            current += 1
        }
        var value: UInt32 = 0
        var count = 0
        while current < end {
            let byte = bytes[current]
            current += 1
            count += 1
            if byte == UInt8(ascii: ";") {
                guard let scalar = Unicode.Scalar(value) else {
                    throw corruptPropertyList("Encountered unparseable Unicode sequence at line \(line) while parsing data (input did not result in a real string)")
                }
                return Array(UTF8.encode(scalar)!)
            }
            if count > 8 {
                throw corruptPropertyList("Encountered unparseable unicode sequence at line \(line) while parsing data (too large of a value for a Unicode sequence)")
            }
            guard let digit = digitValue(byte), digit < 10 || isHexadecimal else {
                throw corruptPropertyList("Encountered unexpected character \(name(byte)) at line \(line) while parsing data")
            }
            value = value &* (isHexadecimal ? 16 : 10) &+ digit
        }
        throw unexpectedEnd()
    }

    private func digitValue(_ byte: UInt8) -> UInt32? {
        switch byte {
        case UInt8(ascii: "0")...UInt8(ascii: "9"): return UInt32(byte - UInt8(ascii: "0"))
        case UInt8(ascii: "a")...UInt8(ascii: "f"): return UInt32(byte - UInt8(ascii: "a")) + 10
        case UInt8(ascii: "A")...UInt8(ascii: "F"): return UInt32(byte - UInt8(ascii: "A")) + 10
        default: return nil
        }
    }

    // MARK: Other leaves

    /// Characters outside the alphabet are passed over, and so is an unfinished last group.
    private mutating func parseData() throws(NSError) -> AnyObject {
        var decoded: [UInt8] = []
        var group: UInt32 = 0
        var digits = 0
        var padding = 0
        while current < end && bytes[current] != lessThan {
            let byte = bytes[current]
            if byte == UInt8(ascii: "=") {
                padding += 1
            } else if byte != 0x20 && !(0x09...0x0D).contains(byte) {
                padding = 0
            }
            guard byte < 0x80 else {
                throw corruptPropertyList("Could not interpret <data> on line \(line) (invalid character 0x\(String(byte, radix: 16, uppercase: true)))")
            }
            if let value = base64Value(byte) {
                digits += 1
                group = group << 6 | value
                if digits % 4 == 0 {
                    decoded.append(UInt8(truncatingIfNeeded: group >> 16))
                    if padding < 2 {
                        decoded.append(UInt8(truncatingIfNeeded: group >> 8))
                    }
                    if padding < 1 {
                        decoded.append(UInt8(truncatingIfNeeded: group))
                    }
                }
            }
            current += 1
        }
        try passCloseTag(.data)
        return hasMutableLeaves ? NSMutableData(bytes: decoded, length: decoded.count) : NSData(bytes: decoded, length: decoded.count)
    }

    private func base64Value(_ byte: UInt8) -> UInt32? {
        switch byte {
        case UInt8(ascii: "A")...UInt8(ascii: "Z"): return UInt32(byte - UInt8(ascii: "A"))
        case UInt8(ascii: "a")...UInt8(ascii: "z"): return UInt32(byte - UInt8(ascii: "a")) + 26
        case UInt8(ascii: "0")...UInt8(ascii: "9"): return UInt32(byte - UInt8(ascii: "0")) + 52
        case UInt8(ascii: "+"): return 62
        case UInt8(ascii: "/"): return 63
        case UInt8(ascii: "="): return 0
        default: return nil
        }
    }

    /// `YYYY-MM-DDThh:mm:ssZ`: a year of any number of digits and the rest of two each, none of which
    /// need be one a calendar has.
    private mutating func parseDate() throws(NSError) -> AnyObject {
        guard let date = parseDateText(), (try? passCloseTag(.date)) != nil else {
            throw corruptPropertyList("Could not interpret <date> at line \(line)")
        }
        return NSDate(timeIntervalSinceReferenceDate: date.secondsSinceReference)
    }

    private mutating func parseDateText() -> GregorianDate? {
        var year: Int32 = 0
        let isNegative = current < end && bytes[current] == hyphen
        if isNegative {
            current += 1
        }
        while current < end, let digit = digitValue(bytes[current]), digit < 10 {
            year = year &* 10 &+ Int32(digit)
            current += 1
        }
        guard pass(hyphen),
              let month = parseTwoDigits(), pass(hyphen),
              let day = parseTwoDigits(), pass(UInt8(ascii: "T")),
              let hour = parseTwoDigits(), pass(UInt8(ascii: ":")),
              let minute = parseTwoDigits(), pass(UInt8(ascii: ":")),
              let second = parseTwoDigits(), pass(UInt8(ascii: "Z")) else {
            return nil
        }
        return GregorianDate(year: isNegative ? 0 &- year : year, month: month, day: day, hour: hour, minute: minute, second: second)
    }

    private mutating func pass(_ byte: UInt8) -> Bool {
        guard current < end, bytes[current] == byte else {
            return false
        }
        current += 1
        return true
    }

    private mutating func parseTwoDigits() -> Int? {
        guard current + 2 < end else {
            return nil
        }
        current += 2
        guard let high = digitValue(bytes[current - 2]), let low = digitValue(bytes[current - 1]), high < 10, low < 10 else {
            return nil
        }
        return Int(high * 10 + low)
    }

    private mutating func parseReal() throws(NSError) -> AnyObject {
        let text = try parseText()
        let words: [(String, Double)] = [
            ("nan", .nan), ("+infinity", .infinity), ("-infinity", -.infinity), ("infinity", .infinity),
            ("-inf", -.infinity), ("inf", .infinity), ("+inf", .infinity),
        ]
        let word = words.first { text.compare($0.0, options: [.caseInsensitive, .literal]) == .orderedSame }
        guard let value = word?.1 ?? PropertyListXMLParser.real(text.units) else {
            throw corruptPropertyList("Encountered misformatted real on line \(line)")
        }
        try passCloseTag(.real)
        return NSNumber(value: value)
    }

    /// White space and a decimal number, which must be the whole text.
    private static func real(_ units: [UInt16]) -> Double? {
        let number = units.drop { unit in
            unit < 0x21 || (0x7F...0xA0).contains(unit) || (0x2000...0x200B).contains(unit) || unit == 0x3000
        }
        let allowed = Array("+-.0123456789eE".utf16)
        guard number.allSatisfy(allowed.contains) else {
            return nil
        }
        return Double(String(decoding: number, as: UTF16.self))
    }

    /// Whether white space of an integer is here: one byte up to the space or from 0x7F to 0xA0, or
    /// the first of the three bytes of a wide space, of which the others are then in that range.
    private func isIntegerWhitespace() -> Bool {
        let first = bytes[current]
        if first < 0x21 || (first > 0x7E && first < 0xA1) {
            return true
        }
        guard end - current >= 3 else {
            return false
        }
        let second = bytes[current + 1], third = bytes[current + 2]
        switch (first, second) {
        case (0xE2, 0x80): return (80...0x8B).contains(third) || third == 0xAF
        case (0xE2, 0x81): return third == 0x9F
        case (0xE3, 0x80): return third == 0x80
        default: return false
        }
    }

    private func integerByte() throws(NSError) -> UInt8 {
        guard current < end else {
            throw corruptPropertyList("Premature end of file after <integer> on line \(line)")
        }
        return bytes[current]
    }

    /// White space, a sign, white space, and decimal digits or `0x` and hexadecimal ones.
    private mutating func parseInteger() throws(NSError) -> AnyObject {
        while current < end && isIntegerWhitespace() {
            current += 1
        }
        var byte = try integerByte()
        if byte == lessThan {
            throw corruptPropertyList("Encountered empty <integer> on line \(line)")
        }
        let isNegative = byte == hyphen
        if isNegative || byte == UInt8(ascii: "+") {
            current += 1
            while current < end && isIntegerWhitespace() {
                current += 1
            }
        }
        var isHexadecimal = false
        var hasZero = false
        if try integerByte() == UInt8(ascii: "0") {
            isHexadecimal = follows("0x", at: current) || follows("0X", at: current)
            hasZero = !isHexadecimal
            current += isHexadecimal ? 2 : 1
        }
        byte = try integerByte()
        while byte == UInt8(ascii: "0") {
            hasZero = true
            current += 1
            byte = try integerByte()
        }
        if byte == lessThan {
            guard hasZero else {
                throw corruptPropertyList("Incomplete <integer> on line \(line)")
            }
            try passCloseTag(.integer)
            return NSNumber(value: Int32(0))
        }
        let value = try parseDigits(radix: isHexadecimal ? 16 : 10, isNegative: isNegative)
        try passCloseTag(.integer)
        if isNegative {
            return NSNumber(value: Int64(truncatingIfNeeded: 0 &- value))
        }
        return Int64(exactly: value).map { NSNumber(value: $0) } ?? NSNumber(value: value)
    }

    private mutating func parseDigits(radix: UInt64, isNegative: Bool) throws(NSError) -> UInt64 {
        var value: UInt64 = 0
        var byte = try integerByte()
        while byte != lessThan {
            guard let digit = digitValue(byte) else {
                let code = String(UInt32(bitPattern: Int32(Int8(bitPattern: byte))), radix: 16)
                throw corruptPropertyList("Unknown character '\(name(byte))' (0x\(code)) in <integer> on line \(line)")
            }
            guard digit < radix else {
                throw corruptPropertyList("Hex digit in non-hex <integer> on line \(line)")
            }
            let (product, isTooLarge) = value.multipliedReportingOverflow(by: radix)
            let (sum, isTooLargeWithDigit) = product.addingReportingOverflow(UInt64(digit))
            if isTooLarge || isTooLargeWithDigit {
                throw corruptPropertyList("Integer overflow in <integer> on line \(line)")
            }
            value = sum
            if isNegative && value > Int64.min.magnitude {
                throw corruptPropertyList("Integer underflow in <integer> on line \(line)")
            }
            current += 1
            byte = try integerByte()
        }
        return value
    }
}

internal func makeMutableString(_ units: [UInt16]) -> NSMutableString {
    NSString(characters: units, length: units.count).mutableCopy() as! NSMutableString
}
