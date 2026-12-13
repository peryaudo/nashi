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
    case UInt8(ascii: "I"): return NSNumber(value: UInt32(truncatingIfNeeded: value.longLongValue))
    case UInt8(ascii: "q"): return NSNumber(value: value.longLongValue)
    default: nashiUnimplemented("NSObject.setValue(_:forKey:)")
    }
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

private func decimal(_ value: NSObject, allowingUnderflow: Bool) -> Decimal {
    let number = (value as? NSNumber)
        ?? NSNumber(value: (value as? NSString)?.doubleValue ?? keyDoubleValue(value))
    let result = number.decimalValue
    if !result.isNaN { return result }
    // O11. Sum propagates decimal underflow as NaN. Average requires conversion.
    let magnitude = number.doubleValue.magnitude
    if allowingUnderflow, magnitude > 0, magnitude < Decimal.leastNonzeroMagnitude._doubleValue {
        return .nan
    }
    nashiUnimplemented("NSObject.value(forKeyPath:)")
}

private func elements(_ collection: NSObject) -> [Any] {
    if let array = collection as? NSArray { return array.map { $0 } }
    if let set = collection as? NSSet { return set.allObjects }
    if let ordered = collection as? NSOrderedSet { return ordered.array }
    nashiUnimplemented("NSObject.value(forKeyPath:)")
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
    guard let path = path as String? else { nashiUnimplemented("NSObject.value(forKeyPath:)") }
    let members = elements(collection)
    func project(_ member: Any) -> NSObject? {
        (member as! NSObject).value(forKeyPath: path) as! NSObject?
    }
    switch op {
    case .sumKeyValueOperator, .averageKeyValueOperator:
        let averaging = op == .averageKeyValueOperator
        var total = Decimal.zero
        for member in members {
            if let value = project(member) { total += decimal(value, allowingUnderflow: !averaging) }
        }
        if averaging {
            guard !members.isEmpty else { return nil }
            total /= Decimal(members.count)
            // O11. Decimal division reports underflow as NaN.
            guard !total.isNaN else { nashiUnimplemented("NSObject.value(forKeyPath:)") }
        }
        return NSDecimalNumber(decimal: total)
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
    case .unionOfObjectsKeyValueOperator, .distinctUnionOfObjectsKeyValueOperator:
        guard collection is NSArray || (collection is NSSet && op == .distinctUnionOfObjectsKeyValueOperator) else {
            nashiUnimplemented("NSObject.value(forKeyPath:)")
        }
        // O23 omits nil. Apply the same rule to O14, which records only type and count.
        let values = members.compactMap(project)
        if op == .unionOfObjectsKeyValueOperator { return NSArray(array: values) }
        let unique = NSSet(array: values)
        if collection is NSSet { return unique }
        return NSArray(array: unique.allObjects)
    case .unionOfArraysKeyValueOperator, .distinctUnionOfArraysKeyValueOperator,
         .unionOfSetsKeyValueOperator, .distinctUnionOfSetsKeyValueOperator:
        // O15. Deduplicate each inner set's projection before combining sets.
        let distinctSets = op == .distinctUnionOfSetsKeyValueOperator
        let innerSets = distinctSets || op == .unionOfSetsKeyValueOperator
        guard collection is NSArray || (distinctSets && collection is NSSet) else {
            nashiUnimplemented("NSObject.value(forKeyPath:)")
        }
        var values: [Any] = []
        for member in members {
            // O15 projects a key on each inner member. O23 also permits
            // a key naming an array on each outer member.
            if innerSets ? member is NSSet : member is NSArray {
                let projected = elements(member as! NSObject).map { element in
                    guard let value = project(element) else { nashiUnimplemented("NSObject.value(forKeyPath:)") }
                    return value
                }
                values.append(contentsOf: innerSets ? NSSet(array: projected).allObjects : projected)
            } else if !innerSets, let array = project(member) as? NSArray {
                values.append(contentsOf: array)
            } else {
                nashiUnimplemented("NSObject.value(forKeyPath:)")
            }
        }
        if op == .unionOfArraysKeyValueOperator || op == .unionOfSetsKeyValueOperator {
            return NSArray(array: values)
        }
        let unique = NSSet(array: values)
        if collection is NSSet { return unique }
        return NSArray(array: unique.allObjects)
    default:
        nashiUnimplemented("NSObject.value(forKeyPath:)")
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

public let NSKeyValueValidationError: Int = 1024

@_silgen_name("_NashiOrderedRelationshipIndex")
private func orderedRelationshipIndex(_ relationship: NSArray, _ key: NSString, _ object: AnyObject) -> Int

// M0. Use the same indexed mutation search as mutableArrayValue(forKey:).
@_silgen_name("_NashiEditRelationship")
private func editRelationship(_ owner: NSObject, _ key: NSString, _ index: Int,
                              _ object: AnyObject?, _ replace: Bool, _ atEnd: Bool, _ ordered: Bool, _ api: UnsafePointer<CChar>)

@_cdecl("_NashiCreateMutableOrderedSet")
internal func createMutableOrderedSet() -> Unmanaged<NSMutableOrderedSet> {
    .passRetained(NSMutableOrderedSet())
}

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

    override var count: Int {
        switch owner.value(forKey: key) {
        case let relationship as NSOrderedSet: return relationship.count
        case let relationship as NSArray: return relationship.count
        default: nashiUnimplemented("NSObject.mutableOrderedSetValue(forKey:)")
        }
    }

    override func object(at idx: Int) -> Any {
        switch owner.value(forKey: key) {
        case let relationship as NSOrderedSet: return relationship.object(at: idx)
        case let relationship as NSArray: return relationship.object(at: idx)
        default: nashiUnimplemented("NSObject.mutableOrderedSetValue(forKey:)")
        }
    }

    override func index(of object: Any) -> Int {
        switch owner.value(forKey: key) {
        case let relationship as NSOrderedSet: return relationship.index(of: object)
        case let relationship as NSArray: return orderedRelationshipIndex(relationship, key as NSString, object as AnyObject)
        default: nashiUnimplemented("NSObject.mutableOrderedSetValue(forKey:)")
        }
    }

    override func add(_ object: Any) {
        editRelationship(owner, key as NSString, 0, object as AnyObject, false, true, true,
                         "NSObject.mutableOrderedSetValue(forKey:)")
    }

    override func insert(_ object: Any, at idx: Int) {
        editRelationship(owner, key as NSString, idx, object as AnyObject, false, false, true,
                         "NSObject.mutableOrderedSetValue(forKey:)")
    }

    override func removeObject(at idx: Int) {
        editRelationship(owner, key as NSString, idx, nil, false, false, true,
                         "NSObject.mutableOrderedSetValue(forKey:)")
    }

    override func replaceObject(at idx: Int, with object: Any) {
        editRelationship(owner, key as NSString, idx, object as AnyObject, true, false, true,
                         "NSObject.mutableOrderedSetValue(forKey:)")
    }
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
