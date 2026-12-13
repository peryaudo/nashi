// SPDX-License-Identifier: Apache-2.0
// NSArray and NSDictionary R1-R4, NSSet R1-R6, ValueClasses R1-R2, NSCoding Y10 and Y14.
import Foundation

var checks = 0
func check(_ value: Bool, line: Int = #line) {
    precondition(value, "check at line \(line)")
    checks += 1
}

func archive(_ object: Any, _ format: PropertyListSerialization.PropertyListFormat) -> Data {
    let writer = NSKeyedArchiver(requiringSecureCoding: true)
    writer.outputFormat = format
    writer.encode(object, forKey: NSKeyedArchiveRootObjectKey)
    return writer.encodedData
}

func table(_ data: Data) throws -> NSArray {
    let plist = try PropertyListSerialization.propertyList(from: data, format: nil) as! NSDictionary
    return plist.object(forKey: "$objects") as! NSArray
}

func fields(_ objects: NSArray) -> NSDictionary { objects[1] as! NSDictionary }

for cls: NSSecureCoding.Type in [NSArray.self, NSMutableArray.self, NSDictionary.self, NSMutableDictionary.self,
                                NSSet.self, NSMutableSet.self, NSCountedSet.self, NSNull.self,
                                NSData.self, NSMutableData.self, NSDate.self] {
    check(cls.supportsSecureCoding)
}

for format: PropertyListSerialization.PropertyListFormat in [.binary, .xml] {
    func roundTrip<T: NSObject & NSSecureCoding>(_ object: T) throws -> T {
        let data = archive(object, format)
        return try NSKeyedUnarchiver.unarchivedObject(ofClass: T.self, from: data)!
    }

    let array = NSArray(array: ["x", 2])
    let arrayTable = try table(archive(array, format))
    check(arrayTable.count == 5 && (fields(arrayTable)["NS.objects"] as? NSArray)?.count == 2)
    check(arrayTable[2] as? String == "x" && arrayTable[3] as? Int == 2)
    // Y16. The object references describe their own table indices.
    let references = fields(arrayTable)["NS.objects"] as! NSArray
    check(String(describing: references[0]).hasSuffix("{value = 2}"))
    check(String(describing: references[1]).hasSuffix("{value = 3}"))
    let back = try roundTrip(array)
    check(back.isEqual(array) && !(back is NSMutableArray))
    check(try roundTrip(NSArray()).count == 0)
    let mutable = try roundTrip(NSMutableArray())
    mutable.add("y")
    check(mutable.count == 1 && mutable[0] as? String == "y")
    let nested = try roundTrip(NSArray(array: [mutable, mutable]))
    check(!(nested is NSMutableArray) && nested[0] is NSMutableArray)
    check(nested[0] as AnyObject === nested[1] as AnyObject)

    let dictionary = NSDictionary(dictionary: ["k": 7, "s": "text"])
    let dictFields = fields(try table(archive(dictionary, format)))
    check((dictFields["NS.keys"] as? NSArray)?.count == 2 && (dictFields["NS.objects"] as? NSArray)?.count == 2)
    let restored = try roundTrip(dictionary)
    check(restored.isEqual(dictionary) && !(restored is NSMutableDictionary))
    let changing = try roundTrip(NSMutableDictionary(dictionary: ["n": 1]))
    changing.setObject(3, forKey: "s" as NSString)
    check(changing["s"] as? Int == 3 && changing["n"] as? Int == 1)

    check(try roundTrip(NSNull()) === NSNull())
    let set = NSSet(array: ["q", "x", 4])
    let members = try roundTrip(set)
    check(members.isEqual(set) && !(members is NSMutableSet))
    check(try roundTrip(NSSet()).count == 0)
    check(try roundTrip(NSSet(object: "only")).contains("only"))
    let nulls = archive(NSSet(array: ["value", NSNull()]), format)
    let both = try NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSSet.self, NSNull.self, NSString.self], from: nulls) as! NSSet
    check(both.count == 2 && both.contains(NSNull()))
    do {
        _ = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSSet.self, from: nulls)
        fatalError("unlisted null accepted")
    } catch {
        check((error as NSError).domain == NSCocoaErrorDomain && (error as NSError).code == NSCoderReadCorruptError)
    }

    let editable = NSMutableSet(array: ["x", "y"])
    let edit = try roundTrip(editable)
    edit.remove("x")
    check(edit.count == 1 && edit.contains("y"))
    check(try NSKeyedUnarchiver.unarchivedObject(ofClass: NSSet.self, from: archive(editable, format)) is NSMutableSet)
    let counted = NSCountedSet(array: ["a", "a", "b", "a"])
    let counts = try roundTrip(counted)
    check(counts.count == 2 && counts.count(for: "a") == 3 && counts.count(for: "b") == 1)
    counts.remove("a")
    check(counts.count(for: "a") == 2)
    let asSet = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSSet.self, from: archive(counted, format))
    check((asSet as? NSCountedSet)?.count(for: "a") == 3)

    for bytes in [Data(), Data([0, 255, 2, 3, 4])] {
        let source = NSData(data: bytes)
        let objects = try table(archive(source, format))
        check(objects.count == 2 && objects[1] as? Data == bytes)
        check(try roundTrip(source).isEqual(to: bytes))
        let buffer = try roundTrip(NSMutableData(data: bytes))
        check(buffer.isEqual(to: bytes))
        buffer.append([8] as [UInt8], length: 1)
        check(buffer.isEqual(to: bytes + Data([8])))

        // A root NSData is a leaf. Also drive its coding methods directly.
        let writer = NSKeyedArchiver(requiringSecureCoding: true)
        writer.outputFormat = format
        source.encode(with: writer)
        let reader = try NSKeyedUnarchiver(forReadingFrom: writer.encodedData)
        check(NSData(coder: reader)?.isEqual(to: bytes) == true && reader.error == nil)
        reader.finishDecoding()
    }

    let date = NSDate(timeIntervalSinceReferenceDate: -0.625)
    let dates = try table(archive(date, format))
    check(dates.count == 3 && fields(dates)["NS.time"] as? Double == -0.625)
    check((dates[2] as? NSDictionary)?["$classname"] as? String == "NSDate")
    check(try roundTrip(date).timeIntervalSinceReferenceDate == -0.625)

    let calendar = NSCalendar(calendarIdentifier: .gregorian)!
    calendar.firstWeekday = 4
    let decoded = try roundTrip(calendar)
    check(decoded.calendarIdentifier == .gregorian && decoded.firstWeekday == 4)
    check(try roundTrip(NSLocale(localeIdentifier: "de_DE")).localeIdentifier == "de_DE")
}

// Y16. Sort nested JSON, preserving boolean, integer and null leaves.
let tree: [String: Any] = ["z": ["ref": "text"], "a": [NSNumber(value: true), NSNumber(value: UInt64.max), NSNull()]]
check(JSONSerialization.isValidJSONObject(tree))
let json = try JSONSerialization.data(withJSONObject: tree, options: [.sortedKeys])
check(String(decoding: json, as: UTF8.self) == #"{"a":[true,18446744073709551615,null],"z":{"ref":"text"}}"#)
for invalid: Any in [[Double.nan], [Double.infinity], [-Float.infinity], [1: "value"], "scalar"] {
    check(!JSONSerialization.isValidJSONObject(invalid))
}

// Y18. Consume a single layout and advance to the next type.
"I{Pair=cd}i".withCString { start in
    var size = 0, alignment = 0
    let pair = NSGetSizeAndAlignment(start, &size, &alignment)
    check(size == 4 && alignment == 4 && pair == start + 1)
    let last = NSGetSizeAndAlignment(pair, &size, &alignment)
    check(size == 16 && alignment == 8 && String(cString: last) == "i")
    check(NSGetSizeAndAlignment(last, nil, nil).pointee == 0)
}

// NSCoding Y10a. A general keyed coder gets indexed fields in call order.
final class Fields: NSCoder {
    var keys: [String] = []
    var objects: [String: Any] = [:]
    var integers: [String: Int] = [:]
    var written64: [String] = []
    var read64: [String] = []
    override var allowsKeyedCoding: Bool { true }
    override func containsValue(forKey key: String) -> Bool { objects[key] != nil || integers[key] != nil }
    override func encode(_ object: Any?, forKey key: String) {
        keys.append(key)
        objects[key] = object
    }
    override func encode(_ value: Int, forKey key: String) { integers[key] = value }
    override func encode(_ value: Int64, forKey key: String) {
        written64.append(key)
        integers[key] = Int(value)
    }
    override func decodeInt64(forKey key: String) -> Int64 {
        read64.append(key)
        return Int64(integers[key] ?? 0)
    }
    override func decodeObject(forKey key: String) -> Any? { objects[key] }
    override func decodeInteger(forKey key: String) -> Int { integers[key] ?? 0 }
}

let list = Fields()
let values = NSArray(array: [42, "z"])
values.encode(with: list)
check(list.keys == ["NS.object.0", "NS.object.1"])
check(NSArray(coder: list)?.isEqual(values) == true)
let pairs = Fields()
let pair = NSDictionary(dictionary: ["entry": 9])
pair.encode(with: pairs)
check(pairs.keys == ["NS.key.0", "NS.object.0"])
check(NSDictionary(coder: pairs)?.isEqual(pair) == true)

let counters = Fields()
NSCountedSet(array: ["p", "p"]).encode(with: counters)
check(counters.keys == ["NS.object0"] && counters.integers == ["NS.count": 1, "NS.count0": 2])
check(counters.written64 == ["NS.count", "NS.count0"])
check(NSCountedSet(coder: counters)?.count(for: "p") == 2)
check(counters.read64 == ["NS.count", "NS.count0"])
counters.integers["NS.count0"] = Int.max
check(NSCountedSet(coder: counters)?.count(for: "p") == Int.max)
for invalid in [0, -1] {
    counters.integers["NS.count0"] = invalid
    check(NSCountedSet(coder: counters) == nil)
}
counters.integers = ["NS.count": -1]
check(NSCountedSet(coder: counters) == nil)
counters.integers = ["NS.count": 2, "NS.count0": 1, "NS.count1": 1]
check(NSCountedSet(coder: counters) == nil)
counters.objects["NS.object1"] = "p"
check(NSCountedSet(coder: counters) == nil)

// Y19. Duplicate references in an XML archive contribute to one counter.
let countedArchive = archive(NSCountedSet(array: ["member", "member"]), .xml)
let plist = try PropertyListSerialization.propertyList(from: countedArchive, options: [.mutableContainers], format: nil) as! NSMutableDictionary
let tableEntries = plist["$objects"] as! NSMutableArray
let record = tableEntries[1] as! NSMutableDictionary
record["NS.count"] = 2
record["NS.object1"] = record["NS.object0"]
func readCounted(_ multiplicity: Int) throws -> NSCountedSet? {
    record["NS.count1"] = multiplicity
    let data = try PropertyListSerialization.data(fromPropertyList: plist, format: .xml, options: 0)
    return try NSKeyedUnarchiver.unarchivedObject(ofClass: NSCountedSet.self, from: data)
}
let combined = try readCounted(3)
check(combined?.count == 1 && combined?.count(for: "member") == 5)
let half = 1 << 31
record["NS.count0"] = half
let wide = try readCounted(half)
check(wide?.count == 1 && wide?.count(for: "member") == 2 * half)

// Re-encoding the merged member writes one Int64 multiplicity in both formats.
let merged = try readCounted(half + 1)!
check(merged.count == 1 && merged.count(for: "member") == 2 * half + 1)
for format: PropertyListSerialization.PropertyListFormat in [.binary, .xml] {
    let data = archive(merged, format)
    let encoded = fields(try table(data))
    check(encoded["NS.count"] as? Int == 1 && encoded["NS.count0"] as? Int == 2 * half + 1)
    check(encoded["NS.object1"] == nil && encoded["NS.count1"] == nil)
    let restored = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSCountedSet.self, from: data)
    check(restored?.count == 1 && restored?.count(for: "member") == 2 * half + 1)
}

// A large declared size still reads the first record. Stop at its invalid multiplicity.
record["NS.count"] = Int(UInt32.max) + 1
record["NS.count0"] = 0
do {
    _ = try readCounted(1)
    fatalError("accepted zero multiplicity")
} catch {
    let failure = error as NSError
    check(failure.domain == NSCocoaErrorDomain && failure.code == NSCoderReadCorruptError
          && failure.localizedDescription == "*** -[NSCountedSet initWithCoder:]: decode failure at index 0 -- itemCount zero")
}
record["NS.count"] = 2
record["NS.count0"] = 2
// Y19 (Not probed). The target checks the byte size of the merged run.
let maxRun = Int(UInt.max / UInt(MemoryLayout<AnyObject>.stride))
check(try readCounted(maxRun - 2)?.count(for: "member") == maxRun)
for count in [Int.min, -2, 0, maxRun - 1, maxRun + 1, Int.max - 1, Int.max] {
    do {
        _ = try readCounted(count)
        fatalError("accepted invalid archive counter")
    } catch {
        let reason = count == 0 ? "decode failure at index 1 -- itemCount zero"
            : "cannot store \(count) instances of item 'member' in this version"
        let failure = error as NSError
        check(failure.domain == NSCocoaErrorDomain && failure.code == NSCoderReadCorruptError
              && failure.localizedDescription == "*** -[NSCountedSet initWithCoder:]: " + reason)
    }
}

// NSCoding D6, Y18. Keyless arrays, data and dates pair the sequential primitives.
final class Sequential: NSCoder {
    var types: [String] = []
    var words: [Data] = []
    var calls: [String] = []
    var members: [Any?] = []
    var afterCount: (() -> Void)?

    override func encode(_ object: Any?) {
        calls.append("object")
        members.append(object)
    }
    override func decodeObject() -> Any? {
        calls.append("read object")
        return members.removeFirst()
    }

    // Y18. Use the byte primitives for the data payload and record the outer calls too.
    override func encode(_ data: Data) {
        calls.append("data")
        data.withUnsafeBytes { encodeBytes($0.baseAddress, length: $0.count) }
    }
    override func decodeData() -> Data? {
        calls.append("read data")
        var length = 0
        guard let bytes = decodeBytes(withReturnedLength: &length) else { return nil }
        return Data(bytes: bytes, count: length)
    }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at address: UnsafeMutableRawPointer, size: Int) {
        calls.append("read \(String(cString: type)) \(size)")
        decodeValue(ofObjCType: type, at: address)
    }
    override func encodeValue(ofObjCType type: UnsafePointer<CChar>, at address: UnsafeRawPointer) {
        let name = String(cString: type)
        types.append(name)
        let sizes = ["I": 4, "[3c]": 3, "d": 8, "i": 4]
        words.append(Data(bytes: address, count: sizes[name]!))
        if name == "i" || name == "I" { afterCount?() }
    }
    override func decodeValue(ofObjCType type: UnsafePointer<CChar>, at address: UnsafeMutableRawPointer) {
        precondition(types.removeFirst() == String(cString: type))
        let word = words.removeFirst()
        word.copyBytes(to: address.assumingMemoryBound(to: UInt8.self), count: word.count)
    }
}
let sequential = Sequential()
let payload = Data([5, 0, 9])
NSData(data: payload).encode(with: sequential)
NSDate(timeIntervalSinceReferenceDate: -3.25).encode(with: sequential)
check(sequential.types == ["I", "[3c]", "d"])
check(NSMutableData(coder: sequential)?.isEqual(to: payload) == true)
check(NSDate(coder: sequential)?.timeIntervalSinceReferenceDate == -3.25)
check(sequential.words.isEmpty)
check(sequential.calls == ["data", "read data", "read d 8"])

let arrays = Sequential()
let changingArray = NSMutableArray(array: ["first", 2])
arrays.afterCount = { changingArray.removeAllObjects() }
changingArray.encode(with: arrays)
check(changingArray.count == 0 && arrays.types == ["i"])
let restoredArray = NSMutableArray(coder: arrays)
check(restoredArray?.isEqual(to: ["first", 2]) == true)
check(arrays.calls == ["object", "object", "read i 4", "read object", "read object"])
check(arrays.members.isEmpty && arrays.words.isEmpty)
let empty = Sequential()
NSArray().encode(with: empty)
check(NSArray(coder: empty)?.count == 0 && empty.calls == ["read i 4"])
let malformed = Sequential()
var negative: Int32 = -1
malformed.encodeValue(ofObjCType: "i", at: &negative)
check(NSArray(coder: malformed) == nil && malformed.calls == ["read i 4"])
let missing = Sequential()
NSArray(array: ["x"]).encode(with: missing)
missing.members[0] = nil
check(NSArray(coder: missing) == nil && missing.members.isEmpty)

// Y18. Mutating a source set from the first call must leave its snapshot intact.
for source in [NSSet(array: ["item"]), NSMutableSet(array: ["item"]), NSCountedSet(array: ["item", "item"])] {
    let writer = Sequential()
    writer.afterCount = { (source as? NSMutableSet)?.removeAllObjects() }
    source.encode(with: writer)
    let counted = source is NSCountedSet
    check(writer.types == (counted ? ["I", "I"] : ["I"]))
    check(writer.calls == ["object"] && writer.members.count == 1 && writer.members[0] as? String == "item")
    check(writer.members[0].map { String(describing: type(of: $0)) } == "NSTaggedPointerString")
    check(writer.words == (counted ? [Data([1, 0, 0, 0]), Data([2, 0, 0, 0])] : [Data([1, 0, 0, 0])]))
}

// NSCoding D19. A back reference shares the instance under initialization.
let cycle = NSMutableArray()
cycle.add(cycle)
let cyclicData = archive(cycle, .binary)
cycle.removeAllObjects()
let decodedCycle = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSMutableArray.self, from: cyclicData)!
check(decodedCycle.count == 1 && decodedCycle[0] as AnyObject === decodedCycle)
decodedCycle.removeAllObjects()

print("checks: \(checks)")
