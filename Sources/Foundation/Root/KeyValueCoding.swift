// SPDX-License-Identifier: Apache-2.0
// Selector spelling, collection operators and constants (docs/spec/Foundation/KVC.md).

import ObjectiveC
@_spi(SwiftCorelibsFoundation) import FoundationEssentials
internal import NashiRuntime

// G1–G4, T1–T2. The argument is the original key even for an uppercase initial.
@_cdecl("_NashiKeySelector")
internal func keySelector(_ key: NSString, _ prefix: UnsafePointer<CChar>, _ capitalize: Bool,
                          _ suffix: UnsafePointer<CChar>) -> Selector {
    let name = key as String
    let stem = capitalize ? name.prefix(1).uppercased() + name.dropFirst() : name
    return Selector(String(cString: prefix) + stem + String(cString: suffix))
}

// T4. NSString's conversions are Swift members here.
@_cdecl("_NashiKeyNumber")
internal func keyNumber(_ value: NSString, _ type: UInt8) -> NSNumber {
    switch type {
    case UInt8(ascii: "B"): return NSNumber(value: value.boolValue)
    case UInt8(ascii: "f"): return NSNumber(value: value.floatValue)
    case UInt8(ascii: "d"): return NSNumber(value: value.doubleValue)
    case UInt8(ascii: "i"): return NSNumber(value: value.intValue)
    default: return NSNumber(value: value.longLongValue)
    }
}

// NSNumber.md [N], KVC.md O11. Keep the decimal total alongside the double
// representation used by NSNumber's scalar conversions and the Swift bridge.
@objc(NSDecimalNumber)
open class NSDecimalNumber: NSNumber, @unchecked Sendable {
    private var total: Decimal?

    internal convenience init(total: Decimal) {
        self.init(value: total._doubleValue)
        self.total = total
    }

    open override var decimalValue: Decimal { total ?? super.decimalValue }
}

@_silgen_name("_NashiCompareKeyValues")
private func compareKeyValues(_ lhs: AnyObject, _ rhs: AnyObject) -> Int

private func compare(_ lhs: NSObject, _ rhs: NSObject) -> Int {
    if let a = lhs as? NSNumber, let b = rhs as? NSNumber {
        return a.compare(b).rawValue
    }
    if let a = lhs as? NSString, let b = rhs as? NSString {
        return a.compare(b as String).rawValue
    }
    return compareKeyValues(lhs, rhs)
}

@_silgen_name("_NashiKeyDoubleValue")
private func keyDoubleValue(_ object: AnyObject) -> Double

private func decimal(_ value: NSObject) -> Decimal {
    if let number = value as? NSNumber { return number.decimalValue }
    let double = (value as? NSString)?.doubleValue ?? keyDoubleValue(value)
    return double.isFinite ? NSNumber(value: double).decimalValue : .nan
}

private func elements(_ collection: NSObject) -> [Any] {
    if let array = collection as? NSArray { return array.map { $0 } }
    if let set = collection as? NSSet { return set.allObjects }
    if let ordered = collection as? NSOrderedSet { return ordered.array }
    preconditionFailure("Expected a collection for a nesting operator")
}

// O1–O7, O10–O19. Project the right path separately on each member so nil
// is still distinguishable from NSNull and duplicates in a set still count.
@_cdecl("_NashiKeyOperator")
internal func keyOperator(_ collection: NSObject, _ key: NSString, _ path: NSString?) -> NSObject? {
    let op = NSKeyValueOperator(rawValue: String((key as String).dropFirst()))
    if op == .countKeyValueOperator {
        if let array = collection as? NSArray { return NSNumber(value: array.count) }
        if let set = collection as? NSSet { return NSNumber(value: set.count) }
        return NSNumber(value: (collection as! NSOrderedSet).count)
    }
    guard let path = path as String? else { preconditionFailure("Missing operator operand") }
    let members = elements(collection)
    func project(_ member: Any) -> NSObject? {
        (member as! NSObject).value(forKeyPath: path) as! NSObject?
    }
    switch op {
    case .sumKeyValueOperator, .averageKeyValueOperator:
        var total = Decimal.zero
        for member in members {
            if let value = project(member) { total += decimal(value) }
        }
        if op == .averageKeyValueOperator {
            guard !members.isEmpty else { return nil }
            total /= Decimal(members.count)
        }
        return NSDecimalNumber(total: total)
    case .minimumKeyValueOperator, .maximumKeyValueOperator:
        var best: NSObject?
        for member in members {
            guard let value = project(member) else { continue }
            if let current = best {
                let ordering = compare(value, current)
                if op == .minimumKeyValueOperator ? ordering >= 0 : ordering <= 0 { continue }
            }
            best = value
        }
        return best
    case .unionOfObjectsKeyValueOperator, .distinctUnionOfObjectsKeyValueOperator,
         .unionOfArraysKeyValueOperator, .distinctUnionOfArraysKeyValueOperator,
         .distinctUnionOfSetsKeyValueOperator:
        let distinct = op != .unionOfObjectsKeyValueOperator && op != .unionOfArraysKeyValueOperator
        precondition(distinct || !(collection is NSSet), "Unsupported union on a set")
        // O14 contradicts the guide's nil-leaf rule (O7) for unionOfObjects.
        func leaf(_ member: Any) -> NSObject {
            guard let value = project(member) else { preconditionFailure("Missing union value") }
            return value
        }
        var values: [Any] = []
        if op == .unionOfObjectsKeyValueOperator {
            values = members.compactMap(project)
        } else if op == .distinctUnionOfObjectsKeyValueOperator {
            values = members.map(leaf)
        } else {
            for member in members {
                values.append(contentsOf: elements(member as! NSObject).map(leaf))
            }
        }
        if !distinct { return NSArray(array: values) }
        let unique = NSSet(array: values)
        if collection is NSSet || op == .distinctUnionOfSetsKeyValueOperator { return unique }
        return NSArray(array: unique.allObjects)
    default:
        preconditionFailure("Unknown collection operator \(key)")
    }
}

// C1–C3
extension NSExceptionName {
    public static let undefinedKeyException = NSExceptionName(rawValue: "NSUnknownKeyException")
}

extension NSKeyValueOperator {
    public static let averageKeyValueOperator = NSKeyValueOperator(rawValue: "avg")
    public static let countKeyValueOperator = NSKeyValueOperator(rawValue: "count")
    public static let distinctUnionOfArraysKeyValueOperator = NSKeyValueOperator(rawValue: "distinctUnionOfArrays")
    public static let distinctUnionOfObjectsKeyValueOperator = NSKeyValueOperator(rawValue: "distinctUnionOfObjects")
    public static let distinctUnionOfSetsKeyValueOperator = NSKeyValueOperator(rawValue: "distinctUnionOfSets")
    public static let maximumKeyValueOperator = NSKeyValueOperator(rawValue: "max")
    public static let minimumKeyValueOperator = NSKeyValueOperator(rawValue: "min")
    public static let sumKeyValueOperator = NSKeyValueOperator(rawValue: "sum")
    public static let unionOfArraysKeyValueOperator = NSKeyValueOperator(rawValue: "unionOfArrays")
    public static let unionOfObjectsKeyValueOperator = NSKeyValueOperator(rawValue: "unionOfObjects")
    public static let unionOfSetsKeyValueOperator = NSKeyValueOperator(rawValue: "unionOfSets")
}

public var NSKeyValueValidationError: Int { 1024 }

// M0. Use the same indexed mutation search as mutableArrayValue(forKey:).
@_silgen_name("_NashiEditRelationship")
private func editRelationship(_ owner: NSObject, _ key: NSString, _ index: Int,
                              _ object: AnyObject?, _ replace: Bool) -> Bool

private final class OrderedRelationship: NSMutableOrderedSet {
    let owner: NSObject
    let key: String

    init(owner: NSObject, key: String) {
        self.owner = owner
        self.key = key
        super.init()
    }

    required init?(coder: NSCoder) {
        nashiUnimplemented("OrderedRelationship.init(coder:)")
    }

    required init(arrayLiteral elements: Any...) {
        nashiUnimplemented("OrderedRelationship.init(arrayLiteral:)")
    }

    private var current: NSOrderedSet { owner.value(forKey: key) as! NSOrderedSet }
    override var count: Int { current.count }
    override func object(at idx: Int) -> Any { current.object(at: idx) }
    override func index(of object: Any) -> Int { current.index(of: object) }

    private func edit(_ idx: Int, _ object: AnyObject?, replace: Bool = false) {
        if editRelationship(owner, key as NSString, idx, object, replace) { return }
        let next = NSMutableOrderedSet(orderedSet: current)
        if let object {
            if replace { next.replaceObject(at: idx, with: object) }
            else { next.insert(object, at: idx) }
        } else {
            next.removeObject(at: idx)
        }
        owner.setValue(next, forKey: key)
    }

    override func insert(_ object: Any, at idx: Int) { edit(idx, object as AnyObject) }
    override func removeObject(at idx: Int) { edit(idx, nil) }
    override func replaceObject(at idx: Int, with object: Any) { edit(idx, object as AnyObject, replace: true) }
}

extension NSObject {
    @objc(mutableOrderedSetValueForKey:)
    open func mutableOrderedSetValue(forKey key: String) -> NSMutableOrderedSet {
        OrderedRelationship(owner: self, key: key)
    }

    @objc(mutableOrderedSetValueForKeyPath:)
    open func mutableOrderedSetValue(forKeyPath path: String) -> NSMutableOrderedSet {
        guard let dot = path.lastIndex(of: ".") else { return mutableOrderedSetValue(forKey: path) }
        let object = value(forKeyPath: String(path[..<dot])) as! NSObject
        return object.mutableOrderedSetValue(forKey: String(path[path.index(after: dot)...]))
    }
}
