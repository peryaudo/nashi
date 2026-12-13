// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 1999-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// Property lists: what an object must be to be one, the XML form written from one, and the reading of
// data in whichever of the three forms it has. Adapted from swiftlang/swift-corelibs-foundation at the
// tag swift-6.4.3-RELEASE: `__CFPropertyListCreateError`, `__CFPropertyListIsValidAux`,
// `_appendEscapedString`, `_plistAppendCharacters`, `_XMLPlistAppendDataUsingBase64`, `_CFAppendXML0`,
// `_CFGenerateXMLPropertyListToData`, `encodingForXMLData`, `_CFPropertyListCreateFromUTF8Data` and
// `_CFPropertyListCreateWithData` of `Sources/CoreFoundation/CFPropertyList.c`;
// the text of a real from `__CFNumberCreateFormattingDescriptionAsFloat64` of
// `Sources/CoreFoundation/CFNumber.c`; and the days of the Gregorian calendar from `__CFYMDFromAbsolute`,
// `__CFAbsoluteFromYMD`, `CFAbsoluteTimeGetGregorianDate` and `CFGregorianDateGetAbsoluteTime` of
// `Sources/CoreFoundation/CFDate.c`. Changed by Nashi: written in Swift over the classes of Foundation;
// errors are thrown; there are no key paths, so every object is read; and a conversion out of the range of an integer takes the nearest value, and
// NaN zero, as the processors of iOS convert. What the codec answers is in
// docs/spec/Foundation/PropertyList.md.

import FoundationEssentials
internal import NashiRuntime

/// The format values and the bits of the options (CFPropertyList.h).
internal enum PropertyListFormatValue {
    static let openStep: UInt = 1
    static let xml: UInt = 100
    static let binary: UInt = 200
}

internal enum PropertyListOption {
    static let mutabilityMask: UInt = 0xFF
    static let mutableContainersAndLeaves: UInt = 2
    static let onlyOpenStep: UInt = 1 << 8
    static let onlyBinary: UInt = 1 << 9
    static let onlyXML: UInt = 1 << 10
}

/// The nesting reading allows, and how often one container may be met in a form without references.
internal let propertyListMaximumDepth = 128
private let propertyListMaximumWidth = 3 * propertyListMaximumDepth

/// Where the user info of the XML parser's error keeps the error of the old-style parser.
private let oldStyleErrorKey = "kCFPropertyListOldStyleParsingError"

internal func propertyListError(_ code: Int, _ text: String) -> NSError {
    NSError(domain: NSCocoaErrorDomain, code: code, userInfo: [NSDebugDescriptionErrorKey: text])
}

internal func corruptPropertyList(_ text: String) -> NSError {
    propertyListError(NSPropertyListReadCorruptError, text)
}

// MARK: - Validity

/// What an object is to a property list.
internal enum PropertyListKind {
    case string(NSString), data(NSData), boolean(Bool), number(NSNumber), date(NSDate)
    case uid(KeyedArchiverUID), array(NSArray), dictionary(NSDictionary), other

    init(_ object: AnyObject) {
        if let string = object as? NSString {
            self = .string(string)
        } else if let number = propertyListNumber(object) {
            self = number.isBoolean ? .boolean(number.boolValue) : .number(number)
        } else if let array = object as? NSArray {
            self = .array(array)
        } else if let dictionary = object as? NSDictionary {
            self = .dictionary(dictionary)
        } else if let data = object as? NSData {
            self = .data(data)
        } else if let date = object as? NSDate {
            self = .date(date)
        } else if let uid = object as? KeyedArchiverUID {
            self = .uid(uid)
        } else {
            self = .other
        }
    }

    var isString: Bool {
        if case .string = self {
            return true
        }
        return false
    }
}

/// Why an object is no property list for a format.
internal struct InvalidPropertyList: Error {
    let reason: String

    init(_ reason: String) {
        self.reason = reason
    }
}

internal struct PropertyListValidator {
    private let format: UInt
    /// The containers on the way down to the object looked at.
    private var path: Set<ObjectIdentifier> = []
    /// How often each container with entries was met, and the container, so that none is made anew at
    /// the address of another.
    private var met: [ObjectIdentifier: (container: AnyObject, times: Int)] = [:]

    private init(format: UInt) {
        self.format = format
    }

    static func validate(_ object: AnyObject, format: UInt) throws {
        var validator = PropertyListValidator(format: format)
        try validator.check(object)
    }

    private mutating func check(_ object: AnyObject) throws {
        let kind = PropertyListKind(object)
        switch kind {
        case .string, .data:
            return
        case .boolean, .number, .date, .uid:
            if format != PropertyListFormatValue.openStep {
                return
            }
        case .array, .dictionary, .other:
            break
        }
        let identity = ObjectIdentifier(object)
        if path.contains(identity) {
            throw InvalidPropertyList("property lists cannot contain recursive container references")
        }
        if let times = met[identity]?.times {
            // Off the active path, this binary reference has already been validated.
            if format == PropertyListFormatValue.binary { return }
            if times > propertyListMaximumWidth {
                throw InvalidPropertyList("Too many nested arrays or dictionaries please use kCFPropertyListBinaryFormat_v1_0 instead which supports references")
            }
        }
        switch kind {
        case .array(let array):
            let elements = objects(of: array)
            enter(object, isEmpty: elements.isEmpty)
            for element in elements {
                try check(element)
            }
        case .dictionary(let dictionary):
            let entries = entries(of: dictionary)
            enter(object, isEmpty: entries.isEmpty)
            for (key, value) in entries {
                guard PropertyListKind(key).isString else {
                    throw InvalidPropertyList("property list dictionaries may only have keys which are CFStrings, not '\(coreFoundationName(of: key))'")
                }
                try check(value)
            }
        default:
            throw InvalidPropertyList("property lists cannot contain objects of type '\(coreFoundationName(of: object))'")
        }
        path.remove(identity)
    }

    /// Keep a strong reference while an identity is in use.
    private mutating func enter(_ container: AnyObject, isEmpty: Bool) {
        path.insert(ObjectIdentifier(container))
        if !isEmpty {
            met[ObjectIdentifier(container), default: (container, 0)].times += 1
        }
    }
}

internal func objects(of array: NSArray) -> [AnyObject] {
    (0..<array.count).map { array.object(at: $0) as AnyObject }
}

internal func entries(of dictionary: NSDictionary) -> [(key: AnyObject, value: AnyObject)] {
    var entries: [(key: AnyObject, value: AnyObject)] = []
    entries.reserveCapacity(dictionary.count)
    dictionary.enumerateKeysAndObjects { key, value, _ in
        entries.append((key as AnyObject, value as AnyObject))
    }
    return entries
}

// MARK: - XML

/// The XML form of a property list, in UTF-8.
internal struct PropertyListXMLWriter {
    private(set) var bytes: [UInt8] = []

    static func data(of object: AnyObject) -> Data {
        var writer = PropertyListXMLWriter()
        writer.append("""
            <?xml version="1.0" encoding="UTF-8"?>
            <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
            <plist version="1.0">

            """)
        writer.append(object, indentation: 0)
        writer.append("</plist>\n")
        return Data(writer.bytes)
    }

    private mutating func append(_ text: String) {
        bytes.append(contentsOf: text.utf8)
    }

    private mutating func indent(_ count: Int) {
        bytes.append(contentsOf: repeatElement(UInt8(ascii: "\t"), count: count))
    }

    /// The characters up to the first that is not ASCII, and the rest unless it has no UTF-8 form.
    private mutating func flush(_ units: inout [UInt16]) {
        let ascii = units.prefix { $0 < 0x80 }
        bytes.append(contentsOf: ascii.map { UInt8($0) })
        if ascii.count < units.count, let rest = encodeText(Array(units[ascii.count...]), .utf8, lossy: false, external: false) {
            bytes.append(contentsOf: rest)
        }
        units.removeAll(keepingCapacity: true)
    }

    private mutating func appendEscaped(_ text: [UInt16]) {
        let size = 64
        var buffer: [UInt16] = []
        buffer.reserveCapacity(size)
        for unit in text {
            // A pair is not split between two buffers.
            if isHighSurrogate(UInt32(unit)) && buffer.count + 2 >= size {
                flush(&buffer)
            }
            switch unit {
            case 0x3C:
                flush(&buffer)
                append("&lt;")
            case 0x3E:
                flush(&buffer)
                append("&gt;")
            case 0x26:
                flush(&buffer)
                append("&amp;")
            default:
                buffer.append(unit)
                if buffer.count == size {
                    flush(&buffer)
                }
            }
        }
        flush(&buffer)
    }

    /// Lines of 76 characters, of which each tab before them takes eight.
    private mutating func appendBase64(_ data: NSData, indentation: Int) {
        let tabs = min(indentation, 8)
        let alphabet = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/".utf8)
        let source = UnsafeRawBufferPointer(start: data.bytes, count: data.length)
        var line: [UInt8] = []
        func flushLine(_ writer: inout PropertyListXMLWriter) {
            writer.indent(tabs)
            writer.bytes.append(contentsOf: line)
            writer.append("\n")
            line.removeAll(keepingCapacity: true)
        }
        var index = 0
        while index < source.count {
            let count = min(3, source.count - index)
            var group: UInt32 = 0
            for offset in 0..<3 {
                group = group << 8 | (offset < count ? UInt32(source[index + offset]) : 0)
            }
            for digit in 0..<4 {
                line.append(digit <= count ? alphabet[Int(group >> (18 - 6 * UInt32(digit))) & 0x3F] : UInt8(ascii: "="))
            }
            index += count
            if line.count >= 76 - 8 * tabs {
                flushLine(&self)
            }
        }
        if !line.isEmpty {
            flushLine(&self)
        }
    }

    private mutating func append(_ object: AnyObject, indentation: Int) {
        indent(indentation)
        switch PropertyListKind(object) {
        case .string(let string):
            append("<string>")
            appendEscaped(string.units)
            append("</string>\n")
        case .uid(let uid):
            append("<dict>\n")
            indent(indentation + 1)
            append("<key>CF$UID</key>\n")
            indent(indentation + 1)
            append("<integer>\(uid.value)</integer>\n")
            indent(indentation)
            append("</dict>\n")
        case .array(let array):
            let elements = objects(of: array)
            if elements.isEmpty {
                append("<array/>\n")
                return
            }
            append("<array>\n")
            for element in elements {
                append(element, indentation: indentation + 1)
            }
            indent(indentation)
            append("</array>\n")
        case .dictionary(let dictionary):
            append(entries(of: dictionary), indentation: indentation)
        case .data(let data):
            append("<data>\n")
            appendBase64(data, indentation: indentation)
            indent(indentation)
            append("</data>\n")
        case .date(let date):
            append("<date>\(GregorianDate(secondsSinceReference: date.timeIntervalSinceReferenceDate).text)</date>\n")
        case .number(let number):
            switch number.contents {
            case .float(let value): append("<real>\(realText(Double(value)))</real>\n")
            case .double(let value): append("<real>\(realText(value))</real>\n")
            case .integer(let value): append("<integer>\(value)</integer>\n")
            case .unsigned(let value): append("<integer>\(value)</integer>\n")
            }
        case .boolean(let value):
            append(value ? "<true/>\n" : "<false/>\n")
        case .other:
            return
        }
    }

    private mutating func append(_ entries: [(key: AnyObject, value: AnyObject)], indentation: Int) {
        if entries.isEmpty {
            append("<dict/>\n")
            return
        }
        append("<dict>\n")
        let literal = ComparisonFlags(.literal)
        let sorted = entries.compactMap { entry in
            (entry.key as? NSString).map { (key: $0.units, value: entry.value) }
        }.sorted {
            compareText(StringUnits($0.key), StringUnits($1.key), literal) < 0
        }
        for (key, value) in sorted {
            indent(indentation + 1)
            append("<key>")
            appendEscaped(key)
            append("</key>\n")
            append(value, indentation: indentation + 1)
        }
        indent(indentation)
        append("</dict>\n")
    }
}

private func realText(_ value: Double) -> String {
    if value.isNaN {
        return "nan"
    }
    if value.isInfinite {
        return value > 0 ? "+infinity" : "-infinity"
    }
    return value == 0 ? "0.0" : String(format: "%.17g", value)
}

// MARK: - Dates

/// A date of the Gregorian calendar, which goes on before the calendar began, in UTC.
internal struct GregorianDate {
    var year: Int32
    var month: Int
    var day: Int
    var hour: Int
    var minute: Int
    var second: Int

    private static let daysBeforeMonth = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334, 365]
    private static let daysOf400Years = 146097

    /// Years count from 2001.
    private static func isLeap(_ year: Int) -> Bool {
        let place = abs((year + 1) % 400)
        return place % 4 == 0 && place != 100 && place != 200 && place != 300
    }

    private static func days(inYear year: Int) -> Int {
        isLeap(year) ? 366 : 365
    }

    /// Nothing for a month there is not.
    private static func days(beforeMonth month: Int, year: Int) -> Int {
        guard daysBeforeMonth.indices.contains(month - 1) else {
            return 0
        }
        return daysBeforeMonth[month - 1] + (month > 2 && isLeap(year) ? 1 : 0)
    }

    init(year: Int32, month: Int, day: Int, hour: Int, minute: Int, second: Int) {
        self.year = year
        self.month = month
        self.day = day
        self.hour = hour
        self.minute = minute
        self.second = second
    }

    init(secondsSinceReference seconds: Double) {
        var days = Int(nearest: (seconds / 86400).rounded(.down))
        var year = days / GregorianDate.daysOf400Years * 400
        days %= GregorianDate.daysOf400Years
        while days < 0 {
            year -= 1
            days += GregorianDate.days(inYear: year)
        }
        while days >= GregorianDate.days(inYear: year) {
            days -= GregorianDate.days(inYear: year)
            year += 1
        }
        var month = days / 33 + 1
        while month < 12 && GregorianDate.days(beforeMonth: month + 1, year: year) <= days {
            month += 1
        }
        self.year = Int32(truncatingIfNeeded: min(year, Int(Int32.max) - 2001) + 2001)
        self.month = month
        day = days - GregorianDate.days(beforeMonth: month, year: year) + 1
        hour = GregorianDate.remainder((seconds / 3600).rounded(.down), 24)
        minute = GregorianDate.remainder((seconds / 60).rounded(.down), 60)
        second = GregorianDate.remainder(seconds, 60)
    }

    /// Not negative, and below the modulus for every date whose days and seconds a Double tells apart.
    private static func remainder(_ value: Double, _ modulus: Double) -> Int {
        let remainder = value - (value / modulus).rounded(.down) * modulus
        return Int(Int32(clamping: Int(nearest: remainder < 0 ? remainder + modulus : remainder)))
    }

    var secondsSinceReference: Double {
        let year = Int(self.year &- 2001)
        var days = Double(year / 400 * GregorianDate.daysOf400Years)
        let rest = year % 400
        for other in rest < 0 ? rest..<0 : 0..<rest {
            days += Double(rest < 0 ? -GregorianDate.days(inYear: other) : GregorianDate.days(inYear: other))
        }
        days += Double(GregorianDate.days(beforeMonth: month, year: rest) + day - 1)
        return days * 86400 + Double(hour * 3600 + minute * 60 + second)
    }

    var text: String {
        String(format: "%04d-%02d-%02dT%02d:%02d:%02dZ", year, Int32(month), Int32(day), Int32(hour), Int32(minute), Int32(second))
    }
}

extension Int {
    /// The integer part, or the nearest integer there is for a value out of range, and 0 for NaN.
    fileprivate init(nearest value: Double) {
        if let exact = Int(exactly: value.rounded(.towardZero)) {
            self = exact
        } else {
            self = value.isNaN ? 0 : value < 0 ? .min : .max
        }
    }
}

// MARK: - Reading

/// The encoding of XML data by its first bytes or the name in its declaration, and the number of
/// bytes of a byte-order mark.
private enum XMLEncoding {
    case utf8(skipping: Int)
    case nativeUTF16
    case other(UInt, skipping: Int)
    case singleByte(Int)
    case icu(String)

    init(_ bytes: [UInt8]) throws(NSError) {
        func starts(_ mark: [UInt8]) -> Bool {
            bytes.count > mark.count && bytes.starts(with: mark)
        }
        if starts([0, 0, 0xFE, 0xFF]) {
            self = .other(String.Encoding.utf32BigEndian.rawValue, skipping: 4)
        } else if starts([0xFF, 0xFE, 0, 0]) {
            self = .other(String.Encoding.utf32LittleEndian.rawValue, skipping: 4)
        } else if starts([0xEF, 0xBB, 0xBF]) {
            self = .utf8(skipping: 3)
        } else if starts([0xFF, 0xFE]) {
            self = .other(String.Encoding.utf16LittleEndian.rawValue, skipping: 2)
        } else if starts([0xFE, 0xFF]) {
            self = .other(String.Encoding.utf16BigEndian.rawValue, skipping: 2)
        } else if bytes.count > 2 && (bytes[0] == 0 || bytes[1] == 0) {
            self = .nativeUTF16
        } else {
            let name = try XMLEncoding.declaredName(bytes)
            switch name.map(NamedEncoding.init(name:)) ?? .implemented(.utf8) {
            case .implemented(let encoding):
                self = encoding == .utf8 ? .utf8(skipping: 0) : .other(encoding.rawValue, skipping: 0)
            case .singleByte(let page):
                self = .singleByte(page)
            case .icu(let converter):
                self = .icu(converter)
            case .known:
                nashiUnimplemented("PropertyListSerialization.propertyList(from:options:format:)")
            case .macRoman:
                throw corruptPropertyList("Could not determine the encoding of the XML data")
            case nil:
                throw corruptPropertyList("Encountered unknown encoding (\(name ?? ""))")
            }
        }
    }

    private static func declaredName(_ bytes: [UInt8]) throws(NSError) -> String? {
        guard bytes.starts(with: "<?xml".utf8) else {
            return nil
        }
        let label = Array("encoding=".utf8)
        var index = 5
        var found = false
        while index < bytes.count && !found {
            if bytes[index] == UInt8(ascii: "?") || bytes[index] == UInt8(ascii: ">") {
                return nil
            }
            guard index + label.count < bytes.count else {
                throw corruptPropertyList("End of buffer while looking for encoding name")
            }
            found = bytes[index..<index + label.count].elementsEqual(label)
            index += found ? label.count : 1
        }
        guard index < bytes.count, bytes[index] == UInt8(ascii: "'") || bytes[index] == UInt8(ascii: "\"") else {
            return nil
        }
        let name = bytes[(index + 1)...].prefix { $0 != bytes[index] }
        guard name.endIndex < bytes.count else {
            return nil
        }
        return String(String.UnicodeScalarView(name.map { Unicode.Scalar($0) }))
    }
}

/// Reads data in any of the three formats or in those the options name: the object and its format.
internal func readPropertyList(_ data: Data, options: UInt) throws(NSError) -> (object: AnyObject, format: UInt) {
    var openStep = options & PropertyListOption.onlyOpenStep != 0
    var binary = options & PropertyListOption.onlyBinary != 0
    var xml = options & PropertyListOption.onlyXML != 0
    if !openStep && !binary && !xml {
        (openStep, binary, xml) = (true, true, true)
    }
    if data.isEmpty {
        throw corruptPropertyList("Cannot parse a NULL or zero-length data")
    }
    let bytes = [UInt8](data)
    // Why the data is no binary property list is not told: the other formats are tried.
    if binary, let object = BinaryPropertyListReader.read(bytes, mutability: options & PropertyListOption.mutabilityMask) {
        return (object, PropertyListFormatValue.binary)
    }
    if !xml && !openStep {
        throw corruptPropertyList("Unsupported property list")
    }
    let text = try PropertyListText(bytes)
    if text.xml.isEmpty {
        throw corruptPropertyList("Conversion of string failed. The string is empty.")
    }
    var xmlError: NSError?
    if xml {
        do throws(NSError) {
            if let object = try PropertyListXMLParser.parse(text.xml, mutability: options & PropertyListOption.mutabilityMask) {
                return (object, PropertyListFormatValue.xml)
            }
        } catch {
            xmlError = error
        }
    }
    if !openStep {
        throw xmlError ?? corruptPropertyList("Unsupported property list")
    }
    let oldStyleError: NSError
    do throws(NSError) {
        guard let units = text.units() else {
            throw corruptPropertyList("Conversion of string failed.")
        }
        return (try OldStylePropertyListParser.parse(units, options: options), PropertyListFormatValue.openStep)
    } catch {
        oldStyleError = error
    }
    guard let xmlError else {
        throw oldStyleError
    }
    var userInfo = xmlError.userInfo
    userInfo[oldStyleErrorKey] = oldStyleError
    throw NSError(domain: xmlError.domain, code: xmlError.code, userInfo: userInfo)
}

/// The text of data that is no binary property list: for the XML parser in UTF-8, and for the
/// old-style parser in UTF-16.
private struct PropertyListText {
    let xml: ArraySlice<UInt8>
    private let whole: [UInt8]
    private let converted: [UInt16]?

    init(_ bytes: [UInt8]) throws(NSError) {
        whole = bytes
        let decoded: [UInt16]?
        switch try XMLEncoding(bytes) {
        case .utf8(let skipped):
            xml = bytes[skipped...]
            converted = nil
            return
        case .nativeUTF16:
            // CFPropertyList.c treats the first pair as a mark, then takes complete
            // native code units without interpreting a second mark (PropertyList.md N17).
            decoded = bytes.withUnsafeBytes { raw in
                stride(from: 2, to: raw.count - 1, by: 2).map { raw.loadUnaligned(fromByteOffset: $0, as: UInt16.self) }
            }
        case .other(let encoding, let skipped):
            let codec = StringEncoding(encoding, for: "PropertyListSerialization.propertyList(from:options:format:)")
            decoded = bytes.withUnsafeBytes { decodeText(UnsafeRawBufferPointer(rebasing: $0[skipped...]), codec) }
        case .singleByte(let page):
            decoded = bytes.withUnsafeBytes { decodePropertyListText($0, codePage: page) }
        case .icu(let name):
            decoded = bytes.withUnsafeBytes { decodePropertyListText($0, name) }
        }
        guard let units = decoded else {
            throw corruptPropertyList("Could not determine the encoding of the XML data (string creation failed)")
        }
        converted = units
        xml = PropertyListText.utf8(units)[...]
    }

    func units() -> [UInt16]? {
        converted ?? whole.withUnsafeBytes { decodeText($0, .utf8) }
    }

    /// The characters up to the first surrogate that is not of a pair.
    private static func utf8(_ units: [UInt16]) -> [UInt8] {
        var bytes: [UInt8] = []
        var decoder = UTF16()
        var iterator = units.makeIterator()
        while case .scalarValue(let scalar) = decoder.decode(&iterator) {
            bytes.append(contentsOf: UTF8.encode(scalar)!)
        }
        return bytes
    }
}
