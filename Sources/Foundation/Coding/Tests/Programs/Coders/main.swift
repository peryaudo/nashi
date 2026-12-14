// SPDX-License-Identifier: Apache-2.0
// docs/spec/Foundation/NSCoding.md C, A, P, B, U, X, D and F.

import Foundation

var checks = 0
func check(_ value: Bool, line: Int = #line) {
    precondition(value, "check at line \(line)")
    checks += 1
}

func code(_ error: (any Error)?) -> Int? {
    guard let error, (error as NSError).domain == NSCocoaErrorDomain else { return nil }
    return (error as NSError).code
}

final class Recording: NSCoder {
    var types: [String] = []
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at address: UnsafeRawPointer) {
        types.append(String(cString: type))
    }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at address: UnsafeMutableRawPointer) {
        let encoding = String(cString: type)
        types.append(encoding)
        if encoding == "I" {
            address.storeBytes(of: UInt32(2), as: UInt32.self)
        } else {
            address.storeBytes(of: UInt16(0x1234), as: UInt16.self)
        }
    }
}

let writer = NSKeyedArchiver(requiringSecureCoding: true)
let bytes: [UInt8] = [1, 4, 9]
writer.encode(42, forKey: "answer")

if let argument = CommandLine.arguments.dropFirst().first {
    var storage: UInt64 = 0
    switch argument {
    case "empty-reader":
        let cls: NSObject.Type = NSKeyedUnarchiver.self
        _ = cls.init()
    case "format": writer.outputFormat = .openStep
    case "finish": writer.finishEncoding(); writer.encode(0, forKey: "late")
    case "array": writer.encodeArray(ofObjCType: "C", count: 0, at: bytes)
    case "fail": writer.failWithError(NSError(domain: "test", code: 7))
    case "conditional": Recording().encodeConditionalObject(nil, forKey: "key")
    case "archive-pointer":
        _ = try withUnsafePointer(to: &storage) { pointer in
            try NSKeyedArchiver.archivedData(withRootObject: NSValue(pointer: pointer), requiringSecureCoding: true)
        }
    case "archive-nonretained":
        let value = NSValue(nonretainedObject: writer)
        _ = try NSKeyedArchiver.archivedData(withRootObject: value, requiringSecureCoding: false)
    case let name where name.hasPrefix("value-"):
        NSValue(bytes: &storage, objCType: String(name.dropFirst("value-".count))).encode(with: writer)
    case "encode-array": writer.encodeArray(ofObjCType: "@", count: 1, at: &storage)
    case "decode-array":
        writer.encodeBytes(&storage, length: 8)
        let reader = try NSKeyedUnarchiver(forReadingFrom: writer.encodedData)
        reader.decodeArray(ofObjCType: "@", count: 1, at: &storage)
    case let name where name.hasPrefix("encode-"):
        writer.encodeValue(ofObjCType: String(name.dropFirst("encode-".count)), at: &storage)
    case let name where name.hasPrefix("decode-"):
        writer.encodeBytes(&storage, length: 8)
        let reader = try NSKeyedUnarchiver(forReadingFrom: writer.encodedData)
        reader.decodeValue(ofObjCType: String(name.dropFirst("decode-".count)), at: &storage, size: 8)
    case "disable-after-enable", "disable-after-read":
        let reader = try NSKeyedUnarchiver(forReadingFrom: writer.encodedData)
        if argument == "disable-after-enable" {
            reader.requiresSecureCoding = false
            reader.requiresSecureCoding = true
        } else {
            _ = reader.decodeInteger(forKey: "answer")
        }
        reader.requiresSecureCoding = false
        print("requiresSecureCoding: \(reader.requiresSecureCoding)")
    case "disable-required":
        let reader = try NSKeyedUnarchiver(forReadingFrom: writer.encodedData)
        reader.requiresSecureCoding = true
        reader.requiresSecureCoding = false
        print("requiresSecureCoding: \(reader.requiresSecureCoding)")
    case "read":
        let reader = try NSKeyedUnarchiver(forReadingFrom: writer.encodedData)
        reader.finishDecoding()
        _ = reader.decodeInteger(forKey: "answer")
    default: break
    }
    print("returned from \(argument)")
    exit(0)
}

let base = Recording()
let className: (AnyClass) -> String = NSStringFromClass
check(className(NSObject.self) == "NSObject")
check(className(NSKeyedArchiver.self) == "NSKeyedArchiver")
check(className(Recording.self) == "Coders.Recording")
check(!base.requiresSecureCoding && !base.allowsKeyedCoding && base.allowedClasses == nil)
check(base.error == nil && base.decodingFailurePolicy == .raiseException && base.systemVersion == 1000)
base.encodeRootObject("root")
base.encodeConditionalObject(nil)
base.encodeBycopyObject("copy")
base.encodeByrefObject("ref")
base.encodeArray(ofObjCType: "C", count: bytes.count, at: bytes)
var count = 0
let result = base.decodeBytes(withReturnedLength: &count)
check(count == 2 && result?.loadUnaligned(as: UInt16.self) == 0x1234)
check(base.types == ["@", "@", "@", "@", "[3C]", "I", "[2c]"])
check(NSCoder.DecodingFailurePolicy(rawValue: -1)?.rawValue == -1)
check(NSCoder.DecodingFailurePolicy.raiseException.rawValue == 0 && NSCoder.DecodingFailurePolicy.setErrorAndReturn.rawValue == 1)
check(NSExceptionName.invalidArgumentException.rawValue == "NSInvalidArgumentException")
check(NSExceptionName.rangeException.rawValue == "NSRangeException")
check(NSExceptionName.invalidArchiveOperationException.rawValue == "NSInvalidArchiveOperationException")
check(NSExceptionName.invalidUnarchiveOperationException.rawValue == "NSInvalidUnarchiveOperationException")
check([NSCoderErrorMinimum, NSCoderErrorMaximum, NSCoderReadCorruptError, NSCoderValueNotFoundError, NSCoderInvalidValueError] == [4864, 4991, 4864, 4865, 4866])

check(writer.systemVersion == 2000 && writer.allowsKeyedCoding && writer.requiresSecureCoding && writer.outputFormat == .binary)
writer.encode(Int.min, forKey: "min")
writer.encode(Int.max, forKey: "max")
writer.encode(Int32.min, forKey: "small")
writer.encode(Int64(Int32.max) + 1, forKey: "overflow")
writer.encode(Double.greatestFiniteMagnitude, forKey: "large")
writer.encode(Float(0.1), forKey: "float")
writer.encode(-0.0, forKey: "zero")
writer.encode(Double.nan, forKey: "nan")
writer.encode(-Double.infinity, forKey: "infinite")
writer.encode(Float.infinity, forKey: "floatInfinity")
writer.encode(Double.leastNonzeroMagnitude, forKey: "tiny")
writer.encode(2, forKey: "flag")
writer.encode(true, forKey: "flag")
writer.encode(nil, forKey: "null")
writer.encode(1, forKey: "$secret")
writer.encode(2, forKey: "e\u{301}")
writer.encodeBytes(bytes, length: bytes.count, forKey: "bytes")
writer.encodeBytes(nil, length: 0, forKey: "nil")
writer.encodeBytes(bytes, length: 0, forKey: "empty")
writer.encode("first" as NSString)
writer.encode(Data([8, 7]))
writer.encodeArray(ofObjCType: "C", count: bytes.count, at: bytes)
writer.encodeBytes(bytes, length: bytes.count)

struct Pair: Codable, Equatable { let a: Int; let b: String }
struct More: Decodable { let a: Int; let b: String; let c: Bool }
struct Broken: Encodable {
    func encode(to encoder: Encoder) throws { throw NSError(domain: "bad", code: 3) }
}
let pair = Pair(a: 8, b: "nine")
try writer.encodeEncodable(pair, forKey: "pair")
try writer.encodeEncodable(13, forKey: "int")
try writer.encodeEncodable(true, forKey: "boolean")
try writer.encodeEncodable(1.25, forKey: "real")
do {
    try writer.encodeEncodable(Broken(), forKey: "absent")
    fatalError("expected encoding to throw")
} catch {
    check((error as NSError).domain == "bad" && (error as NSError).code == 3)
}
let data = writer.encodedData
writer.finishEncoding()
check(data == writer.encodedData && data.starts(with: "bplist00".utf8))
let plist = try PropertyListSerialization.propertyList(from: data, format: nil) as! NSDictionary
let top = plist.object(forKey: "$top") as! NSDictionary
check(plist.count == 4 && plist.object(forKey: "$archiver") as? String == "NSKeyedArchiver" && plist.object(forKey: "$version") as? Int == 100000)
check(top.object(forKey: "$$secret") as? Int == 1 && top.object(forKey: "$0") != nil)

func read() throws -> NSKeyedUnarchiver { try NSKeyedUnarchiver(forReadingFrom: data) }
let configurable = try read()
configurable.requiresSecureCoding = false
check(!configurable.requiresSecureCoding && configurable.decodeInteger(forKey: "answer") == 42)
let reenabled = try read()
reenabled.requiresSecureCoding = false
reenabled.requiresSecureCoding = true
check(reenabled.requiresSecureCoding)
// S6, Y10b. Configure the fresh reader before the first read.
let configured = try read()
check(configured.requiresSecureCoding)
configured.requiresSecureCoding = false
check(!configured.requiresSecureCoding)
check(try configured.decodeTopLevelDecodable(Bool.self, forKey: "boolean") == true)
check(try configured.decodeTopLevelDecodable(Double.self, forKey: "real") == 1.25)
check(try configured.decodeTopLevelDecodable(Pair.self, forKey: "pair") == pair)
let reader = try read()
check(reader.requiresSecureCoding && reader.decodingFailurePolicy == .setErrorAndReturn)
check(reader.decodeInteger(forKey: "min") == Int.min && reader.decodeInteger(forKey: "max") == Int.max)
check(reader.decodeInt64(forKey: "small") == Int64(Int32.min))
check(reader.decodeDouble(forKey: "float") == Double(Float(0.1)))
check(reader.decodeDouble(forKey: "zero").sign == .minus && reader.decodeDouble(forKey: "nan").isNaN)
check(reader.decodeDouble(forKey: "infinite") == -.infinity && reader.decodeFloat(forKey: "floatInfinity") == .infinity)
check(reader.decodeDouble(forKey: "tiny") == Double.leastNonzeroMagnitude)
check(reader.decodeBool(forKey: "flag") && !reader.decodeBool(forKey: "missing"))
check(!reader.containsValue(forKey: "$secret") && !reader.containsValue(forKey: "é") && reader.decodeInteger(forKey: "e\u{301}") == 2)
check(reader.containsValue(forKey: "null") && reader.decodeObject(forKey: "null") == nil)
check(reader.decodeBytes(forKey: "nil", returnedLength: &count) == nil && count == 0)
check(reader.decodeBytes(forKey: "empty", returnedLength: &count) != nil && count == 0)
let pointer = reader.decodeBytes(forKey: "bytes", minimumLength: 3)
check(pointer != nil && pointer == reader.decodeBytes(forKey: "bytes", returnedLength: nil))
check(Array(UnsafeBufferPointer(start: pointer, count: 3)) == bytes)
check(reader.decodeBytes(forKey: "missing", minimumLength: 1) == nil && reader.error == nil)
check(reader.decodeObject() as? String == "first" && reader.decodeData() == Data([8, 7]))
var array = [UInt8](repeating: 0, count: bytes.count)
reader.decodeArray(ofObjCType: "C", count: array.count, at: &array)
check(array == bytes)
let sequential = reader.decodeBytes(withReturnedLength: &count)
check(count == 3 && Array(UnsafeRawBufferPointer(start: sequential, count: count)) == bytes)
check(reader.decodeObject() == nil && reader.error == nil)
check(reader.decodeData() == nil && reader.error == nil)

// D6, Y5. A field name can contain type code characters without being a pointer.
let aggregateType = "{Pair=\"x@y\"[2i]}"
let aggregateWriter = NSKeyedArchiver(requiringSecureCoding: true)
let pairValues: [Int32] = [.min, .max]
aggregateWriter.encodeValue(ofObjCType: aggregateType, at: pairValues)
let aggregateReader = try NSKeyedUnarchiver(forReadingFrom: aggregateWriter.encodedData)
var decodedPair: [Int32] = [0, 0]
aggregateReader.decodeValue(ofObjCType: aggregateType, at: &decodedPair, size: 8)
check(decodedPair == pairValues && aggregateReader.error == nil)

// Y5. Supply matching bytes directly so the NSValue decoder must check the type itself.
for type in ["Q", "^v", "*", "@", "#", ":", "{Box=[1^i]}", "(Choice=Q@)"] {
    let fields = NSKeyedArchiver(requiringSecureCoding: true)
    var word: UInt64 = 1
    fields.encode(type, forKey: "NS.type")
    fields.encode(NSData(bytes: &word, length: MemoryLayout<UInt64>.size), forKey: "NS.bytes")
    let decoder = try NSKeyedUnarchiver(forReadingFrom: fields.encodedData)
    let value = NSValue(coder: decoder)
    check(type == "Q" ? value?.value(of: UInt64.self) == word : value == nil)
}

// U4-U6. Each conditional consumes a position, even when the reference stays nil.
let stream = NSKeyedArchiver(requiringSecureCoding: false)
let shared = NSMutableString(string: "shared")
stream.encodeConditionalObject(NSMutableString(string: "unresolved"))
stream.encodeConditionalObject(shared)
stream.encodeRootObject(shared)
stream.encodeBycopyObject(shared)
stream.encodeByrefObject(shared)
stream.encodeBytes(bytes, length: bytes.count)
protocol LegacyReading: NSKeyedUnarchiver {
    init(forReadingWith data: Data)
}
final class LegacyReader: NSKeyedUnarchiver, LegacyReading {}
let legacyType: any LegacyReading.Type = LegacyReader.self
let sequentialReader = legacyType.init(forReadingWith: stream.encodedData)
sequentialReader.decodingFailurePolicy = .setErrorAndReturn
check(sequentialReader.decodeObject() == nil)
let resolved = sequentialReader.decodeObject() as? NSMutableString
check(resolved as String? == "shared")
for _ in 0..<3 {
    check(sequentialReader.decodeObject() as AnyObject? === resolved)
}
check(sequentialReader.error == nil)
check(sequentialReader.decodeBytes(withMinimumLength: bytes.count + 1) == nil)
check(code(sequentialReader.error) == 4864)

check(!reader.containsValue(forKey: "absent") && reader.decodeDecodable(Pair.self, forKey: "pair") == pair)
check(try reader.decodeTopLevelDecodable(Int.self, forKey: "int") == 13)
do {
    _ = try reader.decodeTopLevelDecodable(More.self, forKey: "pair")
    fatalError("expected a missing key")
} catch DecodingError.keyNotFound(let key, _) {
    check(key.stringValue == "c" && reader.error == nil)
}
check(reader.decodeDecodable(More.self, forKey: "pair") == nil && code(reader.error) == 4865)
let tooShort = try read()
check(tooShort.decodeBytes(forKey: "bytes", minimumLength: 4) == nil && code(tooShort.error) == 4864)
check(tooShort.decodeInteger(forKey: "answer") == 0)
let narrow = try read()
check(narrow.decodeInt32(forKey: "overflow") == Int32.min && code(narrow.error) == 4864)
let real = try read()
check(real.decodeFloat(forKey: "large") == .infinity && code(real.error) == 4864)
let incompatible = try read()
check(incompatible.decodeInteger(forKey: "flag") == 0 && code(incompatible.error) == 4864)
let xml = NSKeyedArchiver(requiringSecureCoding: false)
xml.outputFormat = .xml
xml.encode("text", forKey: "str")
let xmlReader = try NSKeyedUnarchiver(forReadingFrom: xml.encodedData)
check(xml.encodedData.starts(with: "<?xml".utf8) && xmlReader.decodeObject(forKey: "str") as? String == "text")
for input in [Data(), Data("invalid".utf8), Data(data.dropLast())] {
    do {
        _ = try NSKeyedUnarchiver(forReadingFrom: input)
        fatalError("accepted malformed archive")
    } catch {
        check(code(error) == 4864 && (error as NSError).userInfo.keys.sorted() == [NSDebugDescriptionErrorKey])
    }
}
print("checks: \(checks)")
