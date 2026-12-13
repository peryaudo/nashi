// SPDX-License-Identifier: Apache-2.0
// The program PropertyLists: PropertyListSerialization and the codec below it on the Nashi target
// (Sources/Foundation/PropertyList, ThirdParty/swift-corelibs-foundation, docs/spec/Foundation/PropertyList.md).
// A check beside which a probe of Foundation/PropertyList is named states what the oracle recorded for
// it; the others follow the source that the files of the codec name. Without an argument it prints
// one line for every check that fails and, last, the number of checks made, which the test states.
// With an argument it reaches the member the argument names and must not come back.

import Foundation

typealias Serialization = PropertyListSerialization
typealias Format = PropertyListSerialization.PropertyListFormat

var checks = 0

func check(_ holds: Bool, _ what: @autoclosure () -> String, line: Int = #line) {
    checks += 1
    if !holds {
        print("main.swift:\(line): \(what())")
    }
}

/// Checks that the two are equal and tells both where they are not.
func expect<Value: Equatable>(_ value: Value, _ expected: Value, _ what: String, line: Int = #line) {
    check(value == expected, "\(what): got \(value), expected \(expected)", line: line)
}

func hex(_ data: Data) -> String {
    data.map { String($0 >> 4, radix: 16) + String($0 & 15, radix: 16) }.joined()
}

func bytes(_ hex: String) -> Data {
    let digits = Array(hex.utf8).map { UInt8(Character(Unicode.Scalar($0)).hexDigitValue!) }
    return Data(stride(from: 0, to: digits.count, by: 2).map { digits[$0] << 4 | digits[$0 + 1] })
}

let prologue = """
    <?xml version="1.0" encoding="UTF-8"?>
    <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
    <plist version="1.0">

    """

/// What is between the open and the close tag of the list in the XML form of an object.
func xml(_ object: Any) -> String? {
    guard let data = try? Serialization.data(fromPropertyList: object, format: .xml, options: 0),
          let text = String(data: data, encoding: .utf8), text.hasPrefix(prologue), text.hasSuffix("</plist>\n") else {
        return nil
    }
    return String(text.dropFirst(prologue.count).dropLast("</plist>\n".count))
}

func binary(_ object: Any) -> String? {
    (try? Serialization.data(fromPropertyList: object, format: .binary, options: 0)).map(hex)
}

func thrown(_ body: () throws -> Any) -> NSError? {
    do {
        _ = try body()
        return nil
    } catch {
        return error as NSError
    }
}

func reason(of error: NSError?) -> String? {
    error?.userInfo[NSDebugDescriptionErrorKey] as? String
}

func read(_ data: Data, _ options: Serialization.ReadOptions = []) -> AnyObject? {
    (try? Serialization.propertyList(from: data, options: options, format: nil)).map { $0 as AnyObject }
}

/// The object an element inside `<plist>` is read as.
func element(_ text: String, _ options: Serialization.ReadOptions = []) -> AnyObject? {
    read(Data("<plist>\(text)</plist>".utf8), options)
}

/// What the XML parser says of an element inside `<plist>`.
func complaint(_ text: String) -> String? {
    reason(of: thrown { try Serialization.propertyList(from: Data("<plist>\(text)</plist>".utf8), format: nil) })
}

func oldStyle(_ text: String, _ options: Serialization.ReadOptions = []) -> AnyObject? {
    var format = Format.binary
    guard let object = try? Serialization.propertyList(from: Data(text.utf8), options: options, format: &format), format == .openStep else {
        return nil
    }
    return object as AnyObject
}

/// What the old-style parser says, which the error of the XML parser carries.
func oldStyleComplaint(_ text: String) -> String? {
    let error = thrown { try Serialization.propertyList(from: Data(text.utf8), format: nil) }
    return reason(of: error?.userInfo["kCFPropertyListOldStyleParsingError"] as? NSError)
}

func isMutable(_ object: Any?) -> Bool {
    object is NSMutableArray || object is NSMutableDictionary || object is NSMutableString || object is NSMutableData
}

final class Box: NSObject {}

/// Arrays of so many levels, each the only element of the one around it, and in the last a string.
func nested(_ levels: Int) -> NSArray {
    (1..<levels).reduce(NSArray(object: "a")) { inner, _ in NSArray(object: inner) }
}

if CommandLine.arguments.count > 1 {
    let what = CommandLine.arguments[1]
    switch what {
    case "x-mac-japanese", "x-nextstep", "cp10002":
        _ = read(declared(what, "a", .utf8))
    case "openstep-stream":
        let stream = OutputStream(toMemory: ())
        stream.open()
        _ = Serialization.writePropertyList(["a", "b"], to: stream, format: .openStep, options: 0, error: nil)
    default: break
    }
    print("returned from \(what)")
    exit(0)
}

// MARK: The types

expect([Format.openStep, .xml, .binary].map(\.rawValue), [1, 100, 200], "the raw values of the formats")
expect(Format(rawValue: 7)?.rawValue, 7, "a raw value of no format is kept")
expect([Serialization.MutabilityOptions.mutableContainers, .mutableContainersAndLeaves].map(\.rawValue), [1, 2], "the raw values of the options")
expect([NSPropertyListErrorMinimum, NSPropertyListReadCorruptError, NSPropertyListReadUnknownVersionError, NSPropertyListReadStreamError,
        NSPropertyListWriteStreamError, NSPropertyListWriteInvalidError, NSPropertyListErrorMaximum],
       [3840, 3840, 3841, 3842, 3851, 3852, 4095], "the error codes")

// MARK: What is a property list

func validity(_ object: Any) -> [Bool] {
    [Format.openStep, .xml, .binary].map { Serialization.propertyList(object, isValidFor: $0) }
}

expect(validity("a"), [true, true, true], "v1_root_string")
expect(validity(1), [false, true, true], "v1_root_int")
expect(validity(["a": [Data([1]), "b"]]), [true, true, true], "v2: an array in a dictionary")
expect(validity(["a": [true]]), [false, true, true], "v2: a boolean two levels down")
expect(validity(NSNull()), [false, false, false], "v3_root_nsnull")
expect(validity(NSURL(string: "https://example.org/")!), [false, false, false], "v3_root_nsurl")
let decimal = NSDecimalNumber(string: "1.5")
expect(validity([decimal]), [false, true, true], "v8_decimal")
expect(xml(decimal), "<real>1.5</real>\n", "w9_kind_decimal_1_5")
expect(binary(decimal), binary(Double(1.5))!, "a decimal writes a binary double")
expect(validity(["value": Decimal(1)]), [false, true, true], "Swift decimal in a dictionary")
expect(xml(Decimal(string: "-0.125")!), "<real>-0.125</real>\n", "Swift decimal fraction")
expect(binary(Decimal.nan), binary(Double.nan)!, "Swift decimal NaN")
for value in [Decimal.leastNonzeroMagnitude, Decimal.greatestFiniteMagnitude] {
    expect(binary(value), binary(NSDecimalNumber(string: value.description))!, "Swift decimal bound \(value)")
}

// S18. The description keeps decimal precision even though the writers use binary64.
let digits = "12345678901234567890.0123456789"
let precise = NSDecimalNumber(string: digits)
expect(precise.description, digits, "decimal description")
expect(NSDecimalNumber(string: nil).description, "NaN", "invalid decimal description")
expect(xml(NSDecimalNumber(string: "0.1")), "<real>0.10000000000000001</real>\n", "decimal XML real")
expect(xml(NSNumber(value: true)), "<true/>\n", "w9_kind_nsnumber_true")
expect(xml(NSNumber(value: Int8(1))), "<integer>1</integer>\n", "w9_kind_nsnumber_int8_1")
expect(validity([1: "a"]), [false, false, false], "v5_swift_int_keys")
let cycle = NSMutableArray()
cycle.add(NSArray(object: cycle))
expect(validity(cycle), [false, false, false], "v6: an array inside itself")
cycle.removeAllObjects()

// A container may be met 385 times where the format has no references, the first time it is the 384 allowed and one more.
func shared(_ times: Int) -> NSArray {
    NSArray(array: Array(repeating: NSArray(object: "a"), count: times))
}
expect(validity(shared(385)), [true, true, true], "a container 385 times")
expect(validity(shared(386)), [false, false, true], "a container 386 times")
expect(validity(NSArray(array: Array(repeating: NSArray(), count: 1000))), [true, true, true], "an empty container any number of times")
let sharedLevel = (1..<12).reduce(NSArray(object: "leaf")) { inner, _ in
    NSArray(array: [inner, inner, inner])
}
expect(validity(sharedLevel), [false, false, true], "v7_shared_twelve_levels")
expect(validity(NSArray(array: [sharedLevel, sharedLevel, NSNull()])), [false, false, false], "invalid sibling after a shared subtree")

// MARK: Writing XML

expect(xml("a<b>&\"'"), "<string>a&lt;b&gt;&amp;\"'</string>\n", "x5_string_markup")
expect(xml(NSArray()), "<array/>\n", "x4_empty_array_root")
expect(xml(NSDictionary()), "<dict/>\n", "x4_empty_dictionary_root")
expect(xml(["b": [1], "a": ["é": true]]), """
    <dict>
    \t<key>a</key>
    \t<dict>
    \t\t<key>é</key>
    \t\t<true/>
    \t</dict>
    \t<key>b</key>
    \t<array>
    \t\t<integer>1</integer>
    \t</array>
    </dict>

    """, "the keys in order and the indentation")
let unordered = NSMutableDictionary()
for key in ["b", "a", "B", "10", "9", "\u{E4}", "a b", ""] {
    unordered.setObject(1, forKey: key as NSString)
}
expect(xml(unordered)?.split(separator: "\n").filter { $0.contains("key") }.map { $0.dropFirst(6).dropLast(6) }.map(String.init),
       ["", "10", "9", "B", "a", "a b", "b", "\u{E4}"], "x3_key_order")
for (value, written) in [(1.0, "1"), (0.1, "0.10000000000000001"), (-0.0, "0.0"), (1e300, "1.0000000000000001e+300"), (.nan, "nan"),
                         (.infinity, "+infinity"), (-.infinity, "-infinity")] as [(Double, String)] {
    expect(xml(value), "<real>\(written)</real>\n", "the real \(value)")
}
expect(xml(NSNumber(value: UInt64.max)), "<integer>18446744073709551615</integer>\n", "w9_kind_uint64_max")
expect(xml(Int.min), "<integer>-9223372036854775808</integer>\n", "the least integer")
expect(xml(Data()), "<data>\n</data>\n", "x12_data_root_0")
expect(xml(Data([0, 1])), "<data>\nAAE=\n</data>\n", "x12_data_root_2")
expect(xml(Data(count: 58)), "<data>\n\(String(repeating: "A", count: 76))\nAA==\n</data>\n", "a line of data")
expect(xml([[Data(count: 60)]])?.contains("\t\t\(String(repeating: "A", count: 60))\n\t\t\(String(repeating: "A", count: 20))\n"), true,
       "two tabs take sixteen characters of a line")

// A character without a UTF-8 form takes the rest of its 64 characters that are not ASCII with it.
func characters(_ units: [UInt16]) -> NSString {
    NSString(characters: units, length: units.count)
}
expect(xml(characters([0x61, 0xD800, 0x62])), "<string>a</string>\n", "a surrogate alone")
expect(xml(characters([0xD800] + Array(repeating: 0x62, count: 64))), "<string>b</string>\n", "the characters after it in the next 64")

for (seconds, written) in [(0, "2001-01-01T00:00:00Z"), (59.999, "2001-01-01T00:00:59Z"), (-0.5, "2000-12-31T23:59:59Z"),
                           (-63177062400, "-001-01-01T00:00:00Z"), (252423993600, "10000-01-01T00:00:00Z"),
                           (.nan, "2001-01-01T00:00:00Z")] as [(Double, String)] {
    expect(xml(Date(timeIntervalSinceReferenceDate: seconds)), "<date>\(written)</date>\n", "the date \(seconds)")
}
// A date out of the range of the calendar's integers is written, with the nearest year there is.
expect(xml(Date(timeIntervalSinceReferenceDate: .infinity))?.hasPrefix("<date>2147483647-"), true, "the date of infinity")
expect(xml(Date(timeIntervalSinceReferenceDate: 1e300))?.hasPrefix("<date>2147483647-"), true, "the date 1e300")
expect(xml(Date(timeIntervalSinceReferenceDate: -.infinity))?.hasPrefix("<date>"), true, "the date of minus infinity")

// MARK: Writing the binary form

expect(binary(NSArray()), "62706c6973743030a0080000000000000101000000000000000100000000000000000000000000000009", "b1_header_trailer")
expect(binary(["k": "k"]), "62706c6973743030d10101516b080b000000000000010100000000000000020000000000000000000000000000000d", "b6_equal_key_and_value")
expect(binary([1.5, 1.5]), "62706c6973743030a20102233ff8000000000000233ff8000000000000080b14000000000000010100000000000000030000000000000000000000000000001d",
       "b6_equal_reals")
expect(binary([Date(timeIntervalSinceReferenceDate: 9), Date(timeIntervalSinceReferenceDate: 9)]),
       "62706c6973743030a20101334022000000000000080b0000000000000101000000000000000200000000000000000000000000000014", "b6_equal_dates")
let distant = Date(timeIntervalSinceReferenceDate: 1e200)
expect(binary([distant, distant] as [Any])?.count, 128,
       "equal dates iOS holds in no pointer are two objects")
expect(binary([true, true]), "62706c6973743030a201010909080b0c000000000000010100000000000000030000000000000000000000000000000d", "b6_equal_bools")
expect(binary(NSNumber(value: UInt64.max)), "62706c6973743030140000000000000000ffffffffffffffff080000000000000101000000000000000100000000000000000000000000000019",
       "b3_number_uint64_max")
expect(binary(Float(1.5)), "62706c6973743030223fc0000008000000000000010100000000000000010000000000000000000000000000000d", "b3_number_float_1_5")
expect(binary(-1), "62706c697374303013ffffffffffffffff080000000000000101000000000000000100000000000000000000000000000011", "b3_number_minus1")
expect(binary("é"), "62706c69737430306100e908000000000000010100000000000000010000000000000000000000000000000b", "b2_string_e_acute")
expect(binary(nested(2000))?.count, 2 * 10044, "b9_nesting_2000")

// B3, B6, N18. Compare the entire binary list, including the object references and trailer.
for (pair, objects) in [
    ([0.0, 0.0], ["a20101", "230000000000000000"]),
    ([1.0, 1.0], ["a20101", "233ff0000000000000"]),
    ([Float(0), Float(0)], ["a20101", "2200000000"]),
    ([Float(1), Float(1)], ["a20101", "223f800000"]),
    ([Float(0), Double(0)], ["a20102", "2200000000", "230000000000000000"]),
    ([Float(1), Double(1)], ["a20102", "223f800000", "233ff0000000000000"]),
    ([0.0, -0.0], ["a20102", "230000000000000000", "238000000000000000"]),
    ([-0.0, -0.0], ["a20102", "238000000000000000", "238000000000000000"]),
    ([Double.infinity, Float.infinity], ["a20101", "237ff0000000000000"]),
    ([-Double.infinity, -Double.infinity], ["a20101", "23fff0000000000000"]),
    ([Float.nan, Double.nan], ["a20101", "237ff8000000000000"]),
    ([-Double.nan, Double(bitPattern: 0x7FF8000000000001)], ["a20101", "237ff8000000000000"]),
    ([Decimal(1), Decimal(string: "1")!], ["a20102", "233ff0000000000000", "233ff0000000000000"]),
    ([NSDecimalNumber(string: "1"), NSDecimalNumber(string: "1")], ["a20102", "233ff0000000000000", "233ff0000000000000"]),
] as [([Any], [String])] {
    expect(binary(pair), hex(list(objects)), "binary references for \(pair)")
}

// MARK: Errors of writing

func writingError(_ object: Any, _ format: Format) -> NSError? {
    thrown { try Serialization.data(fromPropertyList: object, format: format, options: 0) }
}
expect(reason(of: writingError([NSNull()], .xml)), "Property list invalid for format: 100 (property lists cannot contain objects of type 'CFNull')",
       "w4_nsnull_array_depth1_xml")
expect(reason(of: writingError(Box(), .binary)), "Property list invalid for format: 200 (property lists cannot contain objects of type 'CFType')",
       "w3_root_own_object_binary")
expect(reason(of: writingError([1: "a"], .xml)),
       "Property list invalid for format: 100 (property list dictionaries may only have keys which are CFStrings, not 'CFNumber')", "w5_number_key_xml")
expect(reason(of: writingError(shared(386), .xml)),
       "Property list invalid for format: 100 (Too many nested arrays or dictionaries please use kCFPropertyListBinaryFormat_v1_0 instead which supports references)",
       "a container too often for XML")
expect(writingError(NSNull(), .xml).map { [$0.domain, "\($0.code)"] }, [NSCocoaErrorDomain, "3851"], "w3_root_nsnull_xml")
expect(writingError("a", .openStep).map { [$0.domain, "\($0.code)", "\($0.userInfo.count)"] }, ["Foundation._GenericObjCError", "0", "0"], "w2_openstep_valid")
expect(writingError("a", Format(rawValue: 7)!)?.domain, "Foundation._GenericObjCError", "an unknown format")

// MARK: Streams and archive classes (S1, S8, S9, S13, M1)

for kind in [Format.xml, .binary] {
    let value = NSDictionary(dictionary: ["name": "abc", "bytes": Data([2, 4])])
    let bytes = try Serialization.data(fromPropertyList: value, format: kind, options: 0)
    let output = OutputStream(toMemory: ())
    output.open()
    var error: NSError?
    let count = Serialization.writePropertyList(value, to: output, format: kind, options: 0, error: &error)
    expect(count, bytes.count, "the stream write count")
    check(error == nil, "no write error")
    expect(output.streamStatus, .open, "the stream remains open")
    expect(output.property(forKey: .dataWrittenToMemoryStreamKey) as? Data, bytes, "the stream bytes")
    let rebuilt = Stream.PropertyKey(rawValue: "kCFStreamPropertyDataWritten")
    expect(output.property(forKey: rebuilt) as? Data, bytes, "the stream bytes by raw key")
    check(output.property(forKey: Stream.PropertyKey(rawValue: "")) == nil, "empty key on memory output")
    output.close()

    let input = InputStream(data: bytes)
    input.open()
    var detected = Format.openStep
    let list = try Serialization.propertyList(with: input, format: &detected) as! NSDictionary
    expect(detected, kind, "the format of the stream")
    expect(input.streamStatus, .atEnd, "the stream was consumed")
    input.close()
    check((list["name"] as? NSObject)?.classForKeyedArchiver == NSString.self, "the string archive class")
    check((list["bytes"] as? NSObject)?.classForKeyedArchiver == NSData.self, "the data archive class")
    let archive = try NSKeyedArchiver.archivedData(withRootObject: list, requiringSecureCoding: true)
    let classes: [AnyClass] = [NSDictionary.self, NSMutableDictionary.self, NSString.self, NSData.self, NSMutableData.self]
    let back = try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: archive) as! NSDictionary
    expect(back is NSMutableDictionary, kind == .xml, "container mutability after unarchiving")
    check(back["bytes"] is NSMutableData, "data after unarchiving")

    let mutable = try Serialization.propertyList(from: bytes, options: .mutableContainersAndLeaves, format: nil) as! NSDictionary
    check((mutable["name"] as? NSObject)?.classForKeyedArchiver == NSMutableString.self, "mutable string archive class")
    check((mutable["bytes"] as? NSObject)?.classForKeyedArchiver == NSMutableData.self, "mutable data archive class")
}

// T. Nonpositive reads of a data stream leave the next byte available.
do {
    let input = InputStream(data: Data([4, 5]))
    input.open()
    var byte: UInt8 = 0
    expect(input.read(&byte, maxLength: 1), 1, "initial byte count")
    for length in [0, -1, Int.min] {
        expect(input.read(&byte, maxLength: length), 0, "nonpositive read count")
        expect(byte, 4, "unchanged destination")
        expect(input.streamStatus, .open, "read status")
        check(input.hasBytesAvailable && input.streamError == nil, "still readable")
    }
    expect(input.read(&byte, maxLength: 1), 1, "remaining byte count")
    expect(byte, 5, "remaining byte")
    expect(input.streamStatus, .atEnd, "finished input")
    input.close()
}

// A zero-length write ends the memory stream and leaves its data intact.
do {
    let output = OutputStream(toMemory: ())
    check(output.property(forKey: .dataWrittenToMemoryStreamKey) != nil, "t_property_unset_keys: unopened memory output")
    output.open()
    expect(output.write([4], maxLength: 1), 1, "initial write")
    expect(output.write([5], maxLength: 0), 0, "zero-length write")
    expect(output.streamStatus, .atEnd, "finished output")
    check(!output.hasSpaceAvailable, "no space at end of memory output")
    check(output.streamError == nil, "no error after zero-length write")
    expect(output.property(forKey: .dataWrittenToMemoryStreamKey) as? Data, Data([4]), "retained data")
    output.close()
}

// T. Filling the buffer succeeds. Only the next write sets an error.
do {
    var bytes = [UInt8](repeating: 0, count: 3)
    bytes.withUnsafeMutableBufferPointer { buffer in
        let output = OutputStream(toBuffer: buffer.baseAddress!, capacity: buffer.count)
        output.open()
        check(output.hasSpaceAvailable, "room in open buffer")
        check(output.property(forKey: .dataWrittenToMemoryStreamKey) == nil, "t_property_unset_keys: fixed buffer")
        expect(output.write([6, 7, 8], maxLength: 3), 3, "exact write")
        expect(output.streamStatus, .open, "open after exact write")
        check(!output.hasSpaceAvailable, "full buffer before overflow")
        expect(output.write([9], maxLength: 1), -1, "write past capacity")
        expect(output.streamStatus, .error, "error after overflow")
        check(!output.hasSpaceAvailable, "full buffer after overflow")
        check(output.streamError != nil, "overflow sets the stream error")
        output.close()
    }
    expect(bytes, [6, 7, 8], "overflow preserves the buffer")
}

// S4. A failed write leaves the fixed buffer untouched.
var destination = [UInt8](repeating: 0, count: 16)
destination.withUnsafeMutableBufferPointer { buffer in
    let output = OutputStream(toBuffer: buffer.baseAddress!, capacity: buffer.count)
    output.open()
    var error: NSError?
    expect(Serialization.writePropertyList("text", to: output, format: .xml, options: 0, error: &error), 0, "a short buffer")
    expect(error?.code, NSPropertyListWriteStreamError, "a stream write error")
    check(error?.userInfo[NSUnderlyingErrorKey] is NSError, "the underlying stream error")
    expect(output.streamStatus, .error, "failed stream status")
    check(!output.hasSpaceAvailable, "error with unused buffer space")
    output.close()
}
expect(destination, Array(repeating: 0, count: 16), "no partial write")

// S17. A short binary write exposes the stream error directly.
destination.withUnsafeMutableBufferPointer { buffer in
    let output = OutputStream(toBuffer: buffer.baseAddress!, capacity: buffer.count)
    output.open()
    var error: NSError?
    expect(Serialization.writePropertyList("text", to: output, format: .binary, options: 0, error: &error), 0, "short binary write")
    expect(error?.domain, NSPOSIXErrorDomain, "binary stream error domain")
    expect(error?.code, 12, "binary stream error code")
    expect(output.streamStatus, .error, "failed binary stream status")
    output.close()
}
expect(destination, Array(repeating: 0, count: 16), "no partial binary write")

// MARK: Reading XML

var format = Format.binary
let mixed = try Serialization.propertyList(from: Data((prologue + "<dict><key>a</key><array><real> 1.5</real><integer>-0x10</integer><true/></array></dict></plist>").utf8), format: &format)
expect(format, .xml, "the format read")
expect(((mixed as? NSDictionary)?["a"] as? NSArray).map { $0.map { ($0 as! NSNumber).doubleValue } }, [1.5, -16, 1], "the numbers read")
for (written, value) in [("<integer>18446744073709551615</integer>", NSNumber(value: UInt64.max)), ("<integer>-9223372036854775808</integer>", NSNumber(value: Int.min)),
                         ("<integer> + 12</integer>", 12), ("<integer>0X1f</integer>", 31), ("<integer>000</integer>", 0),
                         ("<real>1e999</real>", NSNumber(value: Double.infinity)), ("<real>-INF</real>", NSNumber(value: -Double.infinity))] {
    expect(element(written) as? NSNumber, value, written)
}
expect((element("<real>NaN</real>") as? NSNumber)?.doubleValue.isNaN, true, "a real that is no number")
for (written, what) in [
    ("<integer>18446744073709551616</integer>", "Integer overflow in <integer> on line 1"),
    ("<integer>-9223372036854775809</integer>", "Integer underflow in <integer> on line 1"),
    ("<integer>1f</integer>", "Hex digit in non-hex <integer> on line 1"),
    ("<integer>0x</integer>", "Incomplete <integer> on line 1"),
    ("<integer></integer>", "Encountered empty <integer> on line 1"),
    ("<integer>1.5</integer>", "Unknown character '.' (0x2e) in <integer> on line 1"),
    ("<integer>1é</integer>", "Unknown character 'Ã' (0xffffffc3) in <integer> on line 1"),
    ("<real>1.5x</real>", "Encountered misformatted real on line 1"),
    ("<real>1.5 </real>", "Encountered misformatted real on line 1"),
    ("<real>0x10</real>", "Encountered misformatted real on line 1"),
    ("\n<date>2001-01-01</date>", "Could not interpret <date> at line 2"),
    ("<string>a</array>", "Close tag on line 1 does not match open tag string"),
    ("<string>&nbsp;</string>", "Encountered unknown ampersand-escape sequence at line 1"),
    ("<string>&#xD800;</string>", "Encountered unparseable Unicode sequence at line 1 while parsing data (input did not result in a real string)"),
    ("<string>&#x110000000;</string>", "Encountered unparseable unicode sequence at line 1 while parsing data (too large of a value for a Unicode sequence)"),
    ("<string>&#12a;</string>", "Encountered unexpected character a at line 1 while parsing data"),
    ("<dict><string>a</string></dict>", "Found non-key inside <dict> at line 1"),
    ("<dict><key>a</key></dict>", "Value missing for key inside <dict> at line 1"),
    ("<data>é</data>", "Could not interpret <data> on line 1 (invalid character 0xC3)"),
    ("<array/><array/>", "Encountered unexpected element at line 1 (plist can only include one object)"),
    ("<list/>", "Encountered unknown tag list on line 1"),
    ("<true>a</true>", "Encountered non-empty <true> on line 1"),
    ("<>", "Malformed tag on line 1"),
    ("text", "Encountered unexpected character t on line 1 while looking for open tag"),
    ("", "Encountered empty plist tag"),
    ("<!-- a ", "Unterminated comment started on line 1"),
    ("<string><![CDATA[a]]</string>", "Could not find end of CDATA started on line 1"),
] {
    expect(complaint(written), what, written)
}
expect(element("<string>a<!-- no comment --></string>") == nil, true, "a comment inside a string is none")
expect(element("<string>&lt;&gt;&amp;&apos;&quot;&#233;&#x1F600;<![CDATA[<&]]>z</string>") as? String, "<>&'\"é\u{1F600}<&z", "the references")
expect(element("<data> A A\tE= </data>") as? Data, Data([0, 1]), "data with white space")
expect(element("<data>AAECA</data>") as? Data, Data([0, 1, 2]), "an unfinished group is left out")
expect((element("<date>2001-02-30T24:61:60Z</date>") as? NSDate)?.timeIntervalSinceReferenceDate, 5_274_120, "a date no calendar has")
expect((element("<date>-0001-01-01T00:00:00Z</date>") as? NSDate)?.timeIntervalSinceReferenceDate, -63177062400, "a date before the calendar")
expect((element("<dict><key>a</key><true/><key>a</key><false/></dict>") as? NSDictionary)?["a"] as? Bool, false, "the last value of a key")
expect(element("<dict><key>CF$UID</key><integer>5</integer></dict>") is NSDictionary, false, "a reference of a keyed archive")
expect(element("<dict><key>CF$UID</key><integer>5</integer></dict>").flatMap(xml), "<dict>\n\t<key>CF$UID</key>\n\t<integer>5</integer>\n</dict>\n",
       "a reference written again")
expect(element("<dict><key>CF$UID</key><true/></dict>") is NSDictionary, true, "a boolean is no reference")

func arrays(_ levels: Int) -> String {
    String(repeating: "<array>", count: levels) + String(repeating: "</array>", count: levels)
}
expect(element(arrays(128)) != nil, true, "128 arrays in each other")
expect(complaint(arrays(129)), "Too many nested arrays or dictionaries, failing on line 1", "129 arrays in each other")

let twice = element("<array><string>a long string that no pointer holds</string><string>a long string that no pointer holds</string></array>") as! NSArray
check((twice[0] as AnyObject) === (twice[1] as AnyObject), "equal strings are one object")

// MARK: Encodings

func declared(_ name: String, _ text: String, _ encoding: String.Encoding) -> Data {
    "<?xml version=\"1.0\" encoding=\"\(name)\"?><plist><string>\(text)</string></plist>".data(using: encoding)!
}
expect(read(declared("ISO-8859-1", "é", .isoLatin1)) as? String, "é", "r8_latin1_declared")
expect(read(declared("latin1", "é", .isoLatin1)) as? String, "é", "an alias of the registry")
// ICU aliases resolved by __CFStringEncodingGetFromICUName (PropertyList.md, R10).
var declaredFormat = Format.binary
let latin2 = try Serialization.propertyList(from: declared("latin2", "a", .utf8), format: &declaredFormat)
expect(latin2 as? String, "a", "r10_declared_latin2")
expect(declaredFormat, .xml, "the format of Latin-2 text")
expect(read(declared("ISO-8859-2", "¡", .isoLatin1)) as? String, "Ą", "byte A1 in Latin-2")

// R10, S16, N16, N22. Exercise the declared encoding through the public reader, including
// the ASCII documents that previously reached the unimplemented converter.
for name in ["Shift_JIS", "windows-1252"] {
    let document = Data("<?xml version=\"1.0\" encoding=\"\(name)\"?><plist><array/></plist>".utf8)
    expect(read(document) as? NSArray, [], "empty array declared as \(name)")
}
expect(read(declared("ISO-8859-3", "a", .utf8)) as? String, "a", "Latin-3 ASCII")

func encodedDocument(_ name: String, _ bytes: [UInt8]) -> Data {
    Data("<?xml version=\"1.0\" encoding=\"\(name)\"?><plist><string>".utf8) + Data(bytes) + Data("</string></plist>".utf8)
}

for (name, bytes, expected) in [
    ("ISO-8859-3", [0xA1], "Ħ"), ("latin3", [0xA1], "Ħ"), ("ISO-8859-15", [0xA4], "€"),
    ("ISO-8859-12", [0x41], "A"), ("ISO-8859-16", [0xA4], "€"),
    ("windows-1252", [0x80], "€"), ("cp1251", [0xDF], "Я"), ("Shift_JIS", [0x82, 0xA0], "あ"),
    ("cp1250", [0x80], "€"), ("windows-1251", [0x80], "Ђ"), ("windows-1253", [0x80], "€"),
    ("windows-1254", [0x80], "€"), ("TIS-620", [0xA1], "ก"), ("windows-1257", [0x81], "\u{81}"),
    ("cp1255", [0x80], "€"), ("windows-1256", [0xC1], "ء"), ("cp1257", [0x81], "\u{81}"),
    ("windows-1258", [0x80], "€"), ("cp437", [0xE1], "ß"), ("cp850", [0x80], "Ç"),
    ("cp866", [0x80], "А"),
    ("EUC-JP", [0xA4, 0xA2], "あ"), ("cp1252", [0x80], "€"),
    ("ISO-2022-JP", [0x1B, 0x24, 0x42, 0x24, 0x22, 0x1B, 0x28, 0x42], "あ"),
] as [(String, [UInt8], String)] {
    var format = Format.binary
    let value = try Serialization.propertyList(from: encodedDocument(name, bytes), format: &format)
    expect(value as? String, expected, "read text declared as \(name)")
    expect(format, .xml, "reported format of \(name)")
}
let hiragana: [UInt8] = [0x82, 0xA0]
let multibyte = Array(repeating: hiragana, count: 2500).flatMap { $0 }
for prefix in ["", "a"] {
    let document = encodedDocument("Shift_JIS", Array(prefix.utf8) + multibyte)
    expect(read(document) as? String, prefix + String(repeating: "あ", count: 2500), "split multibyte text")
}
for (name, byte) in [("Shift_JIS", 0x82), ("ISO-8859-3", 0xA5), ("ISO-8859-12", 0xA1),
                     ("cp1250", 0x81), ("windows-1251", 0x98), ("cp1253", 0xAA),
                     ("windows-1254", 0x81), ("windows-1258", 0x81), ("TIS-620", 0xDB),
                     ("windows-1255", 0xD9),
                     // N23 assumptions about unassigned bytes and aliases.
                     ("windows-1250", 0x88), ("cp1255", 0x81), ("cp869", 0x80),
                     ("windows-1252", 0x81), ("cp1252", 0x8D), ("windows-1252", 0x8F),
                     ("windows-1252", 0x90), ("windows-1252", 0x9D)] as [(String, UInt8)] {
    var format = Format.binary
    let error = thrown { try Serialization.propertyList(from: encodedDocument(name, [byte]), format: &format) }
    expect(error?.domain, NSCocoaErrorDomain, "invalid \(name) domain")
    expect(error?.code, NSPropertyListReadCorruptError, "invalid \(name) code")
    expect(reason(of: error), "Could not determine the encoding of the XML data (string creation failed)", "invalid \(name) reason")
    expect(format, .binary, "invalid \(name) preserves format")
}

expect(read(declared("cp819", "é", .isoLatin1)) as? String, "é", "Latin-1 by its ICU alias")
expect(read(declared("ascii7", "a", .ascii)) as? String, "a", "ASCII by its ICU alias")
expect(read(declared("unicode-1-1-utf-8", "é", .utf8)) as? String, "é", "UTF-8 by its ICU alias")
expect(read(declared("cp65001", "é", .utf8)) as? String, "é", "a code page")
expect(read(declared("utf8", "é", .utf8)) as? String, "é", "a name without its hyphen")
expect(read(Data([0xEF, 0xBB, 0xBF]) + declared("UTF-8", "é", .utf8)) as? String, "é", "a byte-order mark of UTF-8")
expect(read(declared("UTF-16", "é", .utf16)) as? String, "é", "UTF-16 with a mark")
// R8, O9, N17. A zero in the first pair selects native UTF-16 and consumes that pair.
expect(read(" <string>ab</string>".data(using: .utf16LittleEndian)!) as? String, "ab", "unmarked native XML")
expect(read(" (a,b)".data(using: .utf16LittleEndian)!) as? [String], ["a", "b"], "unmarked native OpenStep")
for (encoding, text, unexpected) in [
    (String.Encoding.utf16LittleEndian, "<string>ab</string>", "s"),
    (.utf16BigEndian, " <string>ab</string>", "ã"),
] {
    var format = Format.binary
    let error = thrown { try Serialization.propertyList(from: text.data(using: encoding)!, format: &format) }
    expect(reason(of: error), "Unexpected character \(unexpected) at line 1", "unmarked XML in \(encoding)")
    expect(format, .binary, "failed unmarked XML preserves format")
}
expect(read(Data([0, 65, 66, 0])) as? String, "B", "zero first byte also consumes the first pair")
expect(read(Data([32, 0, 65, 0, 66])) as? String, "A", "only whole native code units")
expect(reason(of: thrown { try Serialization.propertyList(from: Data([32, 0, 65]), format: nil) }),
       "Conversion of string failed. The string is empty.", "no whole native code units")
expect(reason(of: thrown { try Serialization.propertyList(from: Data([32, 0, 255, 254, 65, 0]), format: nil) }),
       "Unexpected character ï at line 1", "a second mark is content")
expect(read(Data([0, 0, 0xFE, 0xFF]) + declared("UTF-32", "é", .utf32BigEndian)) as? String, "é", "UTF-32 with a mark")
// The canonical table rejects zero after stripping x-mac-, and ICU has no x-mac-macintosh alias.
for name in ["bogus", "ISO-8859-0", "ISO-8859-17", "ISO-8859-36411", "ISO-8859-9223372036854775807", "ISO-8859-9223372036854775808", "x-mac-macintosh", "x-mac-iso-8859-1", "UTF32LE"] {
    expect(reason(of: thrown { try Serialization.propertyList(from: declared(name, "a", .utf8), format: nil) }), "Encountered unknown encoding (\(name))",
           "the unknown encoding \(name)")
}
for name in ["macintosh", "cp10000", "windows-10000", "mac_intosh", "mac", "csMacintosh", "macroman", "x-mac-roman", "macos-0_2-10.2"] {
    expect(reason(of: thrown { try Serialization.propertyList(from: declared(name, "a", .utf8), format: nil) }),
           "Could not determine the encoding of the XML data", "Mac Roman by the name \(name)")
}
expect(reason(of: thrown { try Serialization.propertyList(from: Data([0, 0, 0xFE, 0xFF, 0, 0x11, 0, 0]), format: nil) }),
       "Could not determine the encoding of the XML data (string creation failed)", "text that is not of its encoding")

// MARK: Reading the old style

let list = "/* c */ { a = (b, \"c d\", <0102 ff>,); 'e' = { }; // f\n g; }"
expect(oldStyle(list) as? NSDictionary, ["a": ["b", "c d", Data([1, 2, 255])] as [Any], "e": [String: String](), "g": "g"] as [String: Any] as NSDictionary, "a list of the old style")
expect(oldStyle("a = b; \"c\" = d;") as? NSDictionary, ["a": "b", "c": "d"], "o8_strings_file_form")
expect(oldStyle("\"\\101\\n\\U00e9\\q\\341\"") as? String, "A\néqÆ", "the escapes")
expect(oldStyle(" \n") as? NSDictionary, [:], "r4_input_space")
for (written, what) in [
    ("(a b)", "Expected terminating ')' for array at line 1"), ("{a = b}", "Missing ';' on line 1"), ("(a) b", "Junk after plist at line 1"),
    ("{a b;}", "Expected ';' or '=' after key at line 1"), ("\"a", "Unterminated quoted string starting on line 1"),
    ("\n\"a\\", "Unterminated backslash sequence on line 2"), ("=", "Unexpected character '0x3d' at line 1"), ("{a = ", "Unexpected EOF while parsing plist"),
    (String(repeating: "(", count: 514), "Expected terminating ')' for array at line 1"),
] {
    expect(oldStyleComplaint(written), what, written)
}
for (written, what) in [("<012>", "Malformed data byte group at line 1; uneven length"), ("<0g>", "Malformed data byte group at line 1; uneven length"),
                        ("<zz>", "Malformed data byte group at line 1; invalid hex"), ("<01", "Expected terminating '>' for data at line 1")] {
    let error = thrown { try Serialization.propertyList(from: Data(written.utf8), format: nil) }
    expect(reason(of: error?.userInfo["kCFPropertyListOldStyleParsingError"] as? NSError ?? error), what, written)
}
expect(oldStyle(String(repeating: "(", count: 513) + String(repeating: ")", count: 513)) != nil, true, "513 arrays in each other")
expect(oldStyle(String(repeating: "(", count: 514) + String(repeating: ")", count: 514)) == nil, true, "514 arrays in each other")

let failure = thrown { try Serialization.propertyList(from: Data("(a b)".utf8), format: nil) }
expect(failure.map { [$0.domain, "\($0.code)"] }, [NSCocoaErrorDomain, "3840"], "the error of reading")
expect(failure?.userInfo.keys.sorted(), [NSDebugDescriptionErrorKey, "kCFPropertyListOldStyleParsingError"], "the errors of both parsers")
expect(reason(of: thrown { try Serialization.propertyList(from: Data(), format: nil) }), "Cannot parse a NULL or zero-length data", "r1_empty_data")

format = .binary
_ = try? Serialization.propertyList(from: Data("(".utf8), format: &format)
expect(format, .binary, "a failure leaves the format as it was")

/// Only the formats that bits 8 to 10 of the options name are tried.
let written = (xml: Data("<array/>".utf8), binary: bytes(binary(NSArray())!), old: Data("()".utf8))
expect([1 << 8, 1 << 9, 1 << 10].map { (bit: UInt) in
    [written.old, written.binary, written.xml].map { read($0, Serialization.ReadOptions(rawValue: bit)) != nil }
}, [[true, false, false], [false, true, false], [false, false, true]], "the formats the options name")

// MARK: Reading the binary form

/// A binary property list of the objects given in hexadecimal digits, of which the first is the root.
func list(_ objects: [String], version: String = "0") -> Data {
    var data = Data("bplist0\(version)".utf8)
    var offsets = Data()
    for object in objects {
        offsets.append(UInt8(data.count))
        data.append(bytes(object))
    }
    let table = data.count
    data.append(offsets)
    data.append(contentsOf: [0, 0, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0, 0, 0, 0, UInt8(objects.count)] + [UInt8](repeating: 0, count: 8))
    data.append(contentsOf: [0, 0, 0, 0, 0, 0, 0, UInt8(table)])
    return data
}
expect(read(list(["10ff"])) as? Int, 255, "q6_width_int1_ff")
expect(read(list(["13ffffffffffffffff"])) as? Int, -1, "q6_width_int8_minus1")
expect(read(list(["140000000000000001ffffffffffffffff"])) as? UInt64, .max, "the high half of sixteen bytes is left out")
expect(read(list(["223fc00000"], version: "x")) as? Float, 1.5, "q1_version_0x")
expect(read(list(["5261e9"])) as? String, "aé", "q7_ascii_string_e9")
expect((read(list(["627761d800"])) as? NSString)?.character(at: 1), 0xD800, "q7_utf16_lone_surrogate")
expect(read(list(["d201010203", "516b", "5170", "5171"])) as? NSDictionary, ["k": "p"], "q4_same_key_twice")
expect(read(list(["d10101", "1001"])) == nil, true, "q4_integer_key")
expect(read(list(["a100"])) == nil, true, "q4_array_holds_itself")
expect(read(list(["a101"])) == nil, true, "q4_reference_equals_count")
expect(read(list(["00"])) is NSNull, true, "q5_marker_null")
expect((read(list(["c20101", "5161"])) as? NSSet)?.count, 1, "q5_marker_set")
expect(read(list(["5f1003616263"])) as? String, "abc", "a count after the marker")
expect(read(list(["5f1004616263"])) == nil, true, "a count beyond the objects")
expect(read(list(["4f13ffffffffffffffff00"])) == nil, true, "a count that is negative")
expect(read(list(["8005"])).flatMap(binary), hex(list(["8005"])), "a reference of a keyed archive written again")
expect(read(list(["237ff0000000000000"])) as? Double, .infinity, "infinity")
expect((read(list(["23fff8000000000000"])) as? NSNumber)?.doubleValue.sign, .plus, "r6_round_trip_non_finite_binary")
expect(read(bytes(binary(nested(128))!)) != nil, true, "128 arrays in each other and a string")
expect(read(bytes(binary(nested(129))!)) == nil, true, "129 arrays in each other and a string")

let pair = read(list(["a20101", "a102", "5161"])) as! NSArray
check((pair[0] as AnyObject) === (pair[1] as AnyObject), "q8_shared_identity_no_options")
let copies = read(list(["a20101", "a102", "5161"]), .mutableContainers) as! NSArray
check((copies[0] as AnyObject) !== (copies[1] as AnyObject), "q8_shared_identity_mutable_containers")

// MARK: Mutability

/// Whether the root, the array, the string, the data and the key of a dictionary with both are mutable.
func mutability(_ data: Data, _ options: Serialization.ReadOptions) -> [Bool] {
    guard let root = read(data, options) as? NSDictionary else {
        return []
    }
    let array = root["k"] as? NSArray
    return [isMutable(root), isMutable(array), isMutable(array?[0]), isMutable(array?[1]), isMutable(root.allKeys[0])]
}
let source: NSDictionary = ["k": ["s", Data([1])] as NSArray]
for (name, data, plain) in [("binary", bytes(binary(source)!), [false, false, false, false, false]),
                            ("XML", try Serialization.data(fromPropertyList: source, format: .xml, options: 0), [true, true, false, false, false]),
                            ("the old style", Data("{k = (s, <01>);}".utf8), [true, true, false, true, false])] {
    expect(mutability(data, []), plain, "\(name) without options")
    expect(mutability(data, .mutableContainers), [true, true, false, plain[3], false], "\(name) with mutable containers")
    expect(mutability(data, .mutableContainersAndLeaves), [true, true, true, true, true], "\(name) with mutable leaves")
}
expect([element("<array/>"), element("<dict/>"), element("<dict></dict>"), element("<array></array>")].map(isMutable), [false, false, false, true],
       "the empty containers of XML")
expect(isMutable(element("<string/>", .mutableContainersAndLeaves)), true, "an empty string that is mutable")

// MARK: The obsolete members

/// Reaches the deprecated members without the compiler's warning.
protocol Obsolete {
    static func dataFromPropertyList(_ plist: Any, format: Format, errorDescription: UnsafeMutablePointer<NSString?>?) -> Data?
    static func propertyListFromData(
        _ data: Data, mutabilityOption: Serialization.MutabilityOptions, format: UnsafeMutablePointer<Format>?,
        errorDescription: UnsafeMutablePointer<NSString?>?
    ) -> Any?
}
extension PropertyListSerialization: Obsolete {}

func obsolete(_ type: any Obsolete.Type) {
    var message: NSString? = "before"
    expect(type.dataFromPropertyList("a", format: .xml, errorDescription: &message) != nil && message == nil, true, "a list written")
    expect(type.dataFromPropertyList("a", format: .openStep, errorDescription: &message) == nil, true, "OpenStep is not written")
    expect(message, "Property list format kCFPropertyListOpenStepFormat not supported for writing", "why it is not")
    expect(type.dataFromPropertyList("a", format: Format(rawValue: 7)!, errorDescription: &message) == nil, true, "an unknown format is not written")
    expect(message, "Unknown format option", "why that is not")
    expect(type.dataFromPropertyList(NSNull(), format: .xml, errorDescription: nil) == nil, true, "no place for the message")
    var format = Format.openStep
    expect(type.propertyListFromData(written.xml, mutabilityOption: [], format: &format, errorDescription: &message) as? NSArray, [], "a list read")
    expect(format == .xml && message == nil, true, "its format")
    expect(type.propertyListFromData(Data("(".utf8), mutabilityOption: [], format: nil, errorDescription: &message) == nil, true, "what is no list is not read")
    expect(message, "No XML content found", "why it is not")
}
obsolete(Serialization.self)

// MARK: Damaged data

/// Whatever the bytes are, reading answers an object, which can be written again, or an error.
var state: UInt64 = 42
func random(_ bound: Int) -> Int {
    state = state &* 6364136223846793005 &+ 1442695040888963407
    return Int(state >> 33) % bound
}
let originals = [bytes(binary(["a": [1, 2.5, "é", Data([1, 2]), Date(), true] as [Any], "b": ["c": "d"]] as [String: Any])!),
                 Data("<plist><dict><key>a</key><array><integer>1</integer><real>2</real><data>AAE=</data><string>&lt;<![CDATA[b]]></string></array></dict></plist>".utf8),
                 Data("{ a = (b, \"c\\101\", <01 02>); /* d */ e; }".utf8)]
var answered = 0
for original in originals {
    for _ in 0..<3000 {
        var damaged = original
        for _ in 0...random(3) {
            damaged[random(damaged.count)] = UInt8(random(256))
        }
        if random(4) == 0 {
            damaged.removeLast(random(damaged.count))
        }
        if let object = read(damaged, Serialization.ReadOptions(rawValue: UInt(random(3)))) {
            answered += 1
            _ = xml(object)
            _ = binary(object)
        }
    }
}
check(answered > 300 && answered < 9000, "\(answered) of 9000 damaged lists were read")

print("checks: \(checks)")
