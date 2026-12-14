// SPDX-License-Identifier: Apache-2.0
// docs/spec/Foundation/NSCoding.md O, R, S, N and F. Exercise the target's Objective-C
// allocation and protocol dispatch as well as the Swift entry points.

import Foundation

var checks = 0
func check(_ value: Bool, line: Int = #line) {
    precondition(value, "check at line \(line)")
    checks += 1
}

func archive(_ value: Any) throws -> Data {
    try NSKeyedArchiver.archivedData(withRootObject: value, requiringSecureCoding: true)
}

func roundTrip<T: NSObject & NSCoding>(_ object: T) throws -> T {
    let data = try archive(object)
    guard let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: T.self, from: data) else {
        fatalError("missing \(T.self)")
    }
    return decoded
}

func expectError(_ code: Int, _ action: () throws -> Any?) {
    do {
        _ = try action()
        fatalError("expected error \(code)")
    } catch {
        check((error as NSError).domain == NSCocoaErrorDomain && (error as NSError).code == code)
    }
}

final class Node: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    nonisolated(unsafe) static var reads = 0
    nonisolated(unsafe) static var writes = 0
    let name: String
    var next: Node?
    weak var indirect: Node?
    var allowed: Set<AnyHashable>?

    init(_ name: String) {
        self.name = name
        super.init()
    }

    init?(coder: NSCoder) {
        Node.reads += 1
        allowed = coder.allowedClasses
        guard let name = coder.decodeObject(of: NSString.self, forKey: "name") else { return nil }
        self.name = name as String
        super.init()
        next = coder.decodeObject(of: [Node.self, NSString.self], forKey: "next") as? Node
        indirect = coder.decodeObject(of: Node.self, forKey: "indirect")
    }

    func encode(with coder: NSCoder) {
        Node.writes += 1
        coder.encode(name, forKey: "name")
        coder.encodeConditionalObject(indirect, forKey: "indirect")
        coder.encode(next, forKey: "next")
    }
}

final class Failure: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    let reports: Bool
    init(_ reports: Bool) { self.reports = reports; super.init() }
    init?(coder: NSCoder) {
        if coder.decodeBool(forKey: "reports") {
            coder.failWithError(NSError(domain: "test", code: 1))
            coder.failWithError(NSError(domain: "test", code: 2))
        }
        return nil
    }
    func encode(with coder: NSCoder) { coder.encode(reports, forKey: "reports") }
}

// F6. A decoding failure can leave a nonnil instance.
final class Partial: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    nonisolated(unsafe) static var reads = 0
    let value: Int
    override init() { value = 9; super.init() }
    init?(coder: NSCoder) {
        Partial.reads += 1
        coder.failWithError(NSError(domain: NSCocoaErrorDomain, code: NSCoderInvalidValueError))
        value = coder.decodeInteger(forKey: "value")
        super.init()
    }
    func encode(with coder: NSCoder) { coder.encode(value, forKey: "value") }
}

struct Problem: CustomNSError {
    static var errorDomain: String { "problem" }
    var errorCode: Int { -4 }
    var errorUserInfo: [String: Any] { ["key": "message"] }
}

// D1, D14, Y15 and Measurement.md U13–U14.
final class AppError: NSError, @unchecked Sendable {}
final class SecureError: NSError, @unchecked Sendable {
    override class var supportsSecureCoding: Bool { true }
}
final class InsecureError: NSError, @unchecked Sendable {
    override class var supportsSecureCoding: Bool { false }
}
class AppNumber: NSNumber, @unchecked Sendable {
    required init?(coder: NSCoder) {
        guard let value = NSNumber(coder: coder) else { return nil }
        super.init(value: value.uint64Value)
    }
    required init(integerLiteral value: Int) { super.init(value: value) }
    required init(floatLiteral value: Double) { super.init(value: value) }
    required init(booleanLiteral value: Bool) { super.init(value: Int8(value ? 1 : 0)) }
    override init(value: UInt64) { super.init(value: value) }
}
class AppMutableString: NSMutableString {}
final class OwnedText: NSMutableString {
    var text = Array("café".utf16)
    override var length: Int { text.count }
    override func character(at index: Int) -> unichar { text[index] }
    override func replaceCharacters(in range: NSRange, with string: String) {
        text.replaceSubrange(range.location..<(range.location + range.length), with: string.utf16)
    }
}
class EmptyString: NSString {
    override var length: Int { 0 }
}
final class SelfArchivingNumber: AppNumber, @unchecked Sendable {
    override var classForKeyedArchiver: AnyClass? { SelfArchivingNumber.self }
    override class var supportsSecureCoding: Bool { true }
}
final class SelfArchivingMutableString: AppMutableString {
    override var classForKeyedArchiver: AnyClass? { SelfArchivingMutableString.self }
    override class var supportsSecureCoding: Bool { true }
}
final class SelfArchivingEmptyString: EmptyString {
    override var classForKeyedArchiver: AnyClass? { SelfArchivingEmptyString.self }
    override class var supportsSecureCoding: Bool { true }
}
final class AppArray: NSArray {
    let items: NSArray
    override init() { items = NSArray(); super.init() }
    override init(objects: UnsafePointer<AnyObject>?, count: Int) {
        items = NSArray(objects: objects, count: count)
        super.init()
    }
    override var count: Int { items.count }
    override func object(at index: Int) -> Any { items.object(at: index) }
}
final class AppDictionary: NSDictionary {
    let entries: NSDictionary
    override init() { entries = NSDictionary(); super.init() }
    override init(objects: UnsafePointer<AnyObject>?, forKeys keys: UnsafePointer<any NSCopying>?, count: Int) {
        entries = NSDictionary(objects: objects, forKeys: keys, count: count)
        super.init()
    }
    override var count: Int { entries.count }
    override func keyEnumerator() -> NSEnumerator { entries.keyEnumerator() }
    override func object(forKey key: Any) -> Any? { entries.object(forKey: key) }
}

// Y15. The secure reader rejects inherited support. An insecure reader still decodes the payload.
let appErrorData = try NSKeyedArchiver.archivedData(
    withRootObject: AppError(domain: "app", code: 41), requiringSecureCoding: false)
expectError(NSCoderReadCorruptError) {
    try NSKeyedUnarchiver.unarchivedObject(ofClass: AppError.self, from: appErrorData)
}
let appErrorReader = try NSKeyedUnarchiver(forReadingFrom: appErrorData)
appErrorReader.requiresSecureCoding = false
let appError = appErrorReader.decodeObject(of: AppError.self, forKey: NSKeyedArchiveRootObjectKey)
check(appError?.domain == "app" && appError?.code == 41 && appErrorReader.error == nil)
// Y15. Substitution must still honor the class's secure coding flag.
let errorWriter = NSKeyedArchiver(requiringSecureCoding: true)
errorWriter.setClassName("renamed", for: SecureError.self)
errorWriter.encode(SecureError(domain: "archive", code: 37), forKey: "failure")
let errorData = errorWriter.encodedData
let errorReader = try NSKeyedUnarchiver(forReadingFrom: errorData)
errorReader.setClass(SecureError.self, forClassName: "renamed")
let restoredError = errorReader.decodeObject(of: NSError.self, forKey: "failure")
check(restoredError is SecureError && restoredError?.code == 37 && errorReader.error == nil)
let refusingReader = try NSKeyedUnarchiver(forReadingFrom: errorData)
refusingReader.setClass(InsecureError.self, forClassName: "renamed")
check(refusingReader.decodeObject(of: NSError.self, forKey: "failure") == nil
      && (refusingReader.error as NSError?)?.code == NSCoderReadCorruptError)
expectError(NSCoderInvalidValueError) { try archive(InsecureError(domain: "archive", code: 37)) }

func inheritedClusterRoundTrip<T: NSObject & NSCoding>(_ object: NSObject, as base: T.Type) throws -> T {
    check(object.classForCoder == base)
    check(object.classForKeyedArchiver == base)
    let data = try archive(object)
    guard let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: base, from: data) else {
        fatalError("missing \(base)")
    }
    check(decoded.isKind(of: base) && !decoded.isKind(of: type(of: object)))
    return decoded
}

check(try inheritedClusterRoundTrip(AppNumber(value: UInt64.max), as: NSNumber.self).uint64Value == UInt64.max)
check(try inheritedClusterRoundTrip(AppMutableString(string: "text"), as: NSMutableString.self) as String == "text")
check(try inheritedClusterRoundTrip(EmptyString(), as: NSString.self).length == 0)

check(try roundTrip(SelfArchivingNumber(value: UInt64.max)).uint64Value == UInt64.max)
check(try roundTrip(SelfArchivingMutableString(string: "text")) as String == "text")
check(try roundTrip(SelfArchivingEmptyString()).length == 0)

// Y3. A compatible class substitution preserves the fields and reentrant references.
class ArchiveSubstitutionBase: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    required init?(coder: NSCoder) { super.init() }
    override init() { super.init() }
    func encode(with coder: NSCoder) {}
}

final class Substituted: ArchiveSubstitutionBase {
    weak var writer: NSKeyedArchiver?
    var getterCalls = 0
    var sawOwner = false

    init(_ writer: NSKeyedArchiver) { self.writer = writer; super.init() }
    required init?(coder: NSCoder) {
        super.init()
        sawOwner = coder.containsValue(forKey: "owner")
    }
    override var classForKeyedArchiver: AnyClass? {
        getterCalls += 1
        if getterCalls == 1 {
            writer?.encode(true, forKey: "inGetter")
            writer?.encodeConditionalObject(self, forKey: "owner")
        }
        return ArchiveSubstitutionBase.self
    }
    override func encode(with coder: NSCoder) { coder.encode(true, forKey: "inEncoder") }
}

let substituting = NSKeyedArchiver(requiringSecureCoding: false)
substituting.setClassName("archive-substitution-base", for: ArchiveSubstitutionBase.self)
let original = Substituted(substituting)
substituting.encode(original, forKey: "object")
let envelope = try PropertyListSerialization.propertyList(from: substituting.encodedData, format: nil) as! NSDictionary
let top = envelope["$top"] as! NSDictionary
let table = envelope["$objects"] as! NSArray
check(top.count == 3 && top["object"] != nil && top["owner"] != nil && top["inGetter"] as? Bool == true)
check(table.count == 3)
let fields = table[1] as! NSDictionary
check(original.getterCalls == 2 && fields["inGetter"] == nil && fields["owner"] == nil && fields["inEncoder"] as? Bool == true)
check(fields["$class"] != nil && (table[2] as! NSDictionary)["$classname"] as? String == "archive-substitution-base")
let restoring = try NSKeyedUnarchiver(forReadingFrom: substituting.encodedData)
restoring.requiresSecureCoding = false
restoring.setClass(Substituted.self, forClassName: "archive-substitution-base")
let restored = restoring.decodeObject(of: Substituted.self, forKey: "object")
let owner = restoring.decodeObject(of: Substituted.self, forKey: "owner")
check(restored?.sawOwner == false && owner === restored && restoring.error == nil)
restoring.finishDecoding()

let owned = OwnedText()
let textData = try archive(owned)
owned.text.removeAll()
let restoredText = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSMutableString.self, from: textData)
check(restoredText as String? == "café" && !(restoredText is OwnedText))

// Y15. The secure read rejects the archived base if only the subclass is allowed.
// Mapping to a subclass with inherited support also fails securely. An insecure
// reader with the same mapping exercises the inherited collection initializer.
func inheritedCollection<T: NSObject & NSSecureCoding>(_ object: T, base: AnyClass) throws -> T {
    let data = try archive(object)
    expectError(NSCoderReadCorruptError) {
        try NSKeyedUnarchiver.unarchivedObject(ofClass: T.self, from: data)
    }
    let className = NSStringFromClass(base)
    let secureReader = try NSKeyedUnarchiver(forReadingFrom: data)
    secureReader.setClass(T.self, forClassName: className)
    let rejected = secureReader.decodeObject(of: T.self, forKey: NSKeyedArchiveRootObjectKey)
    let secureError = secureReader.error as NSError?
    precondition(rejected == nil && secureError?.domain == NSCocoaErrorDomain
                 && secureError?.code == NSCoderReadCorruptError, "Expected secure rejection of \(T.self)")

    let reader = try NSKeyedUnarchiver(forReadingFrom: data)
    reader.requiresSecureCoding = false
    reader.setClass(T.self, forClassName: className)
    defer { reader.finishDecoding() }
    guard let decoded = reader.decodeObject(of: T.self, forKey: NSKeyedArchiveRootObjectKey),
          reader.error == nil else { fatalError("Could not decode \(T.self): \(String(describing: reader.error))") }
    return decoded
}
check(try inheritedCollection(AppArray(array: ["item"]), base: NSArray.self).firstObject as? String == "item")
check(try inheritedCollection(AppDictionary(dictionary: ["key": 8]), base: NSDictionary.self).object(forKey: "key") as? Int == 8)

let a = Node("a")
let b = Node("b")
a.next = b
a.indirect = b
b.next = a
let graph = try archive(a)
let copy = try NSKeyedUnarchiver.unarchivedObject(ofClass: Node.self, from: graph)!
check(copy.next?.name == "b" && copy.next?.next === copy)
check(copy.indirect === copy.next)
check(copy.allowed?.count == 1 && copy.next?.allowed?.count == 2)
check(copy.next?.allowed?.contains { ($0.base as? AnyClass) == NSString.self } == true)
check(Node.reads == 2 && Node.writes == 2)
a.next = nil
copy.next = nil
check(try roundTrip(a).indirect == nil)

let before = Node.reads
expectError(4864) { try NSKeyedUnarchiver.unarchivedObject(ofClass: NSError.self, from: graph) }
check(Node.reads == before)
let reader = try NSKeyedUnarchiver(forReadingFrom: graph)
expectError(4864) { try reader.decodeTopLevelObject(of: NSString.self, forKey: "root") }
check(reader.error == nil && Node.reads == before)
check(reader.decodeObject(of: Node.self, forKey: "root")?.name == "a")
expectError(4865) { try roundTrip(Failure(false)) }
let failure = try NSKeyedUnarchiver(forReadingFrom: archive(Failure(true)))
check(failure.decodeObject(of: Failure.self, forKey: "root") == nil)
check((failure.error as NSError?)?.domain == "test" && (failure.error as NSError?)?.code == 2)
let incomplete = try archive(Partial())
let ordinary = try NSKeyedUnarchiver(forReadingFrom: incomplete)
check(ordinary.decodeObject(of: Partial.self, forKey: "root")?.value == 0)
check((ordinary.error as NSError?)?.code == NSCoderInvalidValueError)
let throwing = try NSKeyedUnarchiver(forReadingFrom: incomplete)
for _ in 0..<2 {
    expectError(NSCoderInvalidValueError) { try throwing.decodeTopLevelObject(of: Partial.self, forKey: "root") }
    check(throwing.error == nil)
}
check(Partial.reads == 2)

// Y12(d). A completed object stays cached after its initializer reports a failure.
final class Reported: NSObject, NSSecureCoding {
    static var supportsSecureCoding: Bool { true }
    nonisolated(unsafe) static var reads = 0
    override init() { super.init() }
    init?(coder: NSCoder) {
        Self.reads += 1
        super.init()
        coder.failWithError(NSError(domain: NSCocoaErrorDomain, code: NSCoderInvalidValueError))
    }
    func encode(with coder: NSCoder) { coder.encode(24, forKey: "tag") }
}
let retry = try NSKeyedUnarchiver(forReadingFrom: archive(Reported()))
expectError(NSCoderInvalidValueError) { try retry.decodeTopLevelObject(of: Reported.self, forKey: "root") }
let recovered = try retry.decodeTopLevelObject(of: Reported.self, forKey: "root")
check(recovered != nil && retry.error == nil && Reported.reads == 1)
check(try retry.decodeTopLevelObject(of: Reported.self, forKey: "root") === recovered)
expectError(4866) { try archive(NSObject()) }
let note = NSNotification(name: .init("event"), object: nil, userInfo: ["count": 3])
expectError(4866) { try archive(note) }
expectError(4866) { try archive(NSError(domain: "bad", code: 1, userInfo: ["note": note])) }

let writer = NSKeyedArchiver(requiringSecureCoding: false)
writer.encode(note, forKey: "event")
let configured = try NSKeyedUnarchiver(forReadingFrom: writer.encodedData)
configured.requiresSecureCoding = false
let decodedEvent = configured.decodeObject(of: NSNotification.self, forKey: "event")
check(decodedEvent?.name.rawValue == "event" && configured.error == nil)
let legacy = try NSKeyedUnarchiver(forReadingFrom: writer.encodedData)
check(legacy.decodeObject(of: NSNotification.self, forKey: "event") == nil && (legacy.error as NSError?)?.code == 4864)
protocol Legacy {
    static func unarchiveTopLevelObjectWithData(_ data: Data) throws -> Any?
}
extension NSKeyedUnarchiver: Legacy {}
let legacyType: any Legacy.Type = NSKeyedUnarchiver.self
let unchecked = try NSKeyedArchiver.archivedData(withRootObject: note, requiringSecureCoding: false)
let event = try legacyType.unarchiveTopLevelObjectWithData(unchecked) as? NSNotification
check(event?.name.rawValue == "event" && event?.userInfo?["count"] as? Int == 3)

let mapped = NSKeyedArchiver(requiringSecureCoding: true)
NSKeyedArchiver.setClassName("global", for: Node.self)
check(mapped.className(for: Node.self) == nil && NSKeyedArchiver.className(for: Node.self) == "global")
mapped.setClassName("local", for: Node.self)
mapped.encode(a, forKey: "one")
mapped.encode(a, forKey: "two")
NSKeyedArchiver.setClassName(nil, for: Node.self)
let unknown = try NSKeyedUnarchiver(forReadingFrom: mapped.encodedData)
check(unknown.decodeObject(of: Node.self, forKey: "one") == nil && (unknown.error as NSError?)?.code == 4864)
let known = try NSKeyedUnarchiver(forReadingFrom: mapped.encodedData)
NSKeyedUnarchiver.setClass(Failure.self, forClassName: "local")
known.setClass(Node.self, forClassName: "local")
let node = known.decodeObject(of: Node.self, forKey: "one")
check(node?.name == "a" && known.decodeObject(of: Node.self, forKey: "two") === node)
// D8, D19, Y12. A new name mapping cannot change the class of a shared object.
known.setClass(Failure.self, forClassName: "local")
expectError(4864) { try known.decodeTopLevelObject(of: [Failure.self], forKey: "two") }
check(known.error == nil && known.decodeObject(of: Node.self, forKey: "two") === node)
NSKeyedUnarchiver.setClass(nil, forClassName: "local")

let units: [UInt16] = [97, 0xd800, 98]
let string = try roundTrip(NSString(characters: units, length: units.count))
check((0..<string.length).map { string.character(at: $0) } == units)
check(string.copy() as AnyObject === string)
check(try !(roundTrip(NSString(string: "abc")) is NSMutableString))
let shared = NSMutableString(string: "same")
let other = NSMutableString(string: "same")
let strings = try archive(NSMutableArray(array: [shared, other, shared]))
let classes = NSSet(array: [NSArray.self, NSString.self]) as! Set<AnyHashable>
let objects = try NSKeyedUnarchiver.unarchivedObject(ofClasses: classes, from: strings) as! NSArray
check(objects.count == 3 && objects[0] is NSMutableString && objects[1] is NSMutableString)
check(objects[0] as AnyObject === objects[2] as AnyObject && objects[0] as AnyObject !== objects[1] as AnyObject)
let root = try archive("string")
check(try root == archive("string"))
check(try NSKeyedUnarchiver.unarchivedObject(ofClass: NSNumber.self, from: root) == nil)
check(try roundTrip(NSNumber(value: true)) === NSNumber(value: true))
for interval in [-1.125, 17.75, -0.0, Double.greatestFiniteMagnitude, .infinity, -.infinity, .nan] {
    let instant = Date(timeIntervalSinceReferenceDate: interval)
    let decoded = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSDate.self, from: archive(instant))
    check(decoded?.timeIntervalSinceReferenceDate.bitPattern == interval.bitPattern)
}
for (number, encoding) in [(NSNumber(value: Int8(-5)), "q"), (NSNumber(value: UInt64.max), "Q"),
                           (NSNumber(value: Float(1.5)), "f"), (NSNumber(value: Double.nan), "d")] {
    let value = try roundTrip(number)
    check(value == number && String(cString: value.objCType) == encoding)
}
let range = NSRange(location: 53, length: 7)
check(try roundTrip(NSValue(range: range)).rangeValue == range)
let error = try roundTrip(NSError(domain: "domain", code: 8, userInfo: ["k": "v", "n": 3]))
check(error.domain == "domain" && error.code == 8 && error.userInfo["k"] as? String == "v" && error.userInfo["n"] as? Int == 3)
let problem = try NSKeyedUnarchiver.unarchivedObject(ofClass: NSError.self, from: archive(Problem()))
check(problem?.domain == "problem" && problem?.code == -4 && problem?.userInfo["key"] as? String == "message")
let numbers = try NSKeyedUnarchiver.unarchivedArrayOfObjects(ofClass: NSNumber.self, from: archive([1, 3, 5]))
check(numbers?.map { $0.intValue } == [1, 3, 5])
let dictionary = try NSKeyedUnarchiver.unarchivedDictionary(ofKeyClass: NSString.self, objectClass: NSNumber.self, from: archive(["k": 7]))
check(dictionary?["k"]?.intValue == 7)
expectError(4864) { try NSKeyedUnarchiver.unarchivedArrayOfObjects(ofClass: NSNumber.self, from: archive([[1], [2]])) }
let measurement = try roundTrip(NSMeasurement(doubleValue: 7.5, unit: UnitLength.meters))
check(measurement.unit.symbol == "m" && measurement.unit !== UnitLength.meters && measurement.doubleValue == 7.5)

// Y10. Re-encoding a decoded unit preserves its identifier independently of its symbol.
func checkSpecifier(_ unit: Unit, _ expected: Int) throws {
    let writer = NSKeyedArchiver(requiringSecureCoding: true)
    unit.encode(with: writer)
    let reader = try NSKeyedUnarchiver(forReadingFrom: writer.encodedData)
    check(reader.containsValue(forKey: "NS.specifier"))
    check(reader.decodeInteger(forKey: "NS.specifier") == expected && reader.error == nil)
}
try checkSpecifier(measurement.unit, 1280)
try checkSpecifier(roundTrip(UnitLength(symbol: "m", converter: UnitConverterLinear(coefficient: 1))), -1)
let energy = try roundTrip(UnitEnergy.joules)
check(energy == UnitEnergy.baseUnit() && energy.symbol == "J")
try checkSpecifier(energy, 3074)
let oldUnit = NSKeyedArchiver(requiringSecureCoding: true)
oldUnit.encode("km", forKey: "NS.symbol")
oldUnit.encode(UnitConverterLinear(coefficient: 1000), forKey: "NS.converter")
let oldReader = try NSKeyedUnarchiver(forReadingFrom: oldUnit.encodedData)
guard let decodedUnit = UnitLength(coder: oldReader) else { fatalError("missing unit") }
check(decodedUnit == UnitLength.kilometers && oldReader.error == nil)
// Measurement.md U7 and U9. A missing archived specifier re-encodes as zero.
try checkSpecifier(decodedUnit, 0)

let direct = NSKeyedArchiver(requiringSecureCoding: true)
NSNumber(value: UInt64.max).encode(with: direct)
NSString(string: "sample").encode(with: direct)
let directReader = try NSKeyedUnarchiver(forReadingFrom: direct.encodedData)
check(NSNumber(coder: directReader)?.uint64Value == UInt64.max)
check(NSString(coder: directReader) as String? == "sample")
print("checks: \(checks)")
