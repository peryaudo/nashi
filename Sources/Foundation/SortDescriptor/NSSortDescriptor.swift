// SPDX-License-Identifier: Apache-2.0
// Descriptor state, evaluation and collection sorting (docs/spec/Foundation/NSSortDescriptor.md).

import ObjectiveC
import FoundationEssentials
import FoundationInternationalization

@objc(NSSortDescriptor)
open class NSSortDescriptor: NSObject, NSCopying, NSSecureCoding {
    private static let defaultSelector = #selector(NSNumber.compare(_:))

    private final class ComparisonBlock {
        let call: Comparator

        init(_ call: @escaping Comparator) {
            self.call = call
        }
    }

    private let sortKey: String?
    private let forward: Bool
    private let comparisonSelector: Selector?
    private let comparisonBlock: ComparisonBlock?
    private var swiftKeyPath: AnyKeyPath?
    private var evaluationAllowed = true

    public init(key: String?, ascending: Bool) {
        sortKey = key
        forward = ascending
        comparisonSelector = Self.defaultSelector
        comparisonBlock = nil
        super.init()
    }

    public init(key: String?, ascending: Bool, selector: Selector?) {
        sortKey = key
        forward = ascending
        comparisonSelector = selector ?? Self.defaultSelector
        comparisonBlock = nil
        super.init()
    }

    public init(key: String?, ascending: Bool, comparator cmptr: @escaping Comparator) {
        sortKey = key
        forward = ascending
        comparisonSelector = nil
        comparisonBlock = ComparisonBlock(cmptr)
        super.init()
    }

    private init(key: String?, ascending: Bool, block: ComparisonBlock) {
        sortKey = key
        forward = ascending
        comparisonSelector = nil
        comparisonBlock = block
        super.init()
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        guard coder.allowsKeyedCoding else { return nil }
        func string(forKey key: String) -> String? {
            guard coder.containsValue(forKey: key) else { return nil }
            return coder.decodeObject(of: NSString.self, forKey: key).map { $0 as String }
        }

        sortKey = string(forKey: "NSKey")
        forward = coder.decodeBool(forKey: "NSAscending")
        comparisonSelector = string(forKey: "NSSelector").map { Selector($0) } ?? Self.defaultSelector
        comparisonBlock = nil
        evaluationAllowed = !coder.requiresSecureCoding
        super.init()
    }

    open var key: String? { sortKey }

    open var ascending: Bool { forward }

    open var selector: Selector? { comparisonSelector }

    open var comparator: Comparator {
        guard let comparisonBlock else {
            preconditionFailure("This sort descriptor was initialized with a selector")
        }
        return comparisonBlock.call
    }

    open func compare(_ object1: Any, to object2: Any) -> ComparisonResult {
        precondition(evaluationAllowed, "Call allowEvaluation() before using a securely decoded sort descriptor")
        let lhs = value(in: object1)
        let rhs = value(in: object2)
        let result: ComparisonResult
        switch (lhs, rhs) {
        case (nil, nil): result = .orderedSame
        case (nil, _): result = .orderedAscending
        case (_, nil): result = .orderedDescending
        case let (lhs?, rhs?):
            if let comparisonBlock {
                result = comparisonBlock.call(lhs, rhs)
            } else {
                result = compareValues(lhs, rhs, using: comparisonSelector!)
            }
        }

        if forward || result == .orderedSame { return result }
        return result == .orderedAscending ? .orderedDescending : .orderedAscending
    }

    private func value(in object: Any) -> Any? {
        let value: Any?
        if let sortKey, sortKey != "self" {
            let receiver = object as AnyObject
            precondition(receiver.responds(to: #selector(NSObject.value(forKeyPath:))), "Object does not support key-value coding")
            value = receiver.value(forKeyPath: sortKey)
        } else {
            value = object
        }
        return value is NSNull ? nil : value
    }

    open var reversedSortDescriptor: Any {
        if let comparisonBlock {
            return NSSortDescriptor(key: sortKey, ascending: !forward, block: comparisonBlock)
        }
        return NSSortDescriptor(key: sortKey, ascending: !forward, selector: comparisonSelector)
    }

    open func allowEvaluation() {
        evaluationAllowed = true
    }

    open func copy(with zone: NSZone? = nil) -> Any { self }

    open func encode(with coder: NSCoder) {
        guard coder.allowsKeyedCoding, comparisonBlock == nil else {
            if let archiver = coder as? NSKeyedArchiver {
                archiver.rejectInvalidCodingValue()
            } else {
                coder.failWithError(codingError(NSCoderInvalidValueError))
            }
            return
        }
        if let sortKey { coder.encode(sortKey, forKey: "NSKey") }
        coder.encode(forward, forKey: "NSAscending")
        coder.encode(false, forKey: "NSReverseNullOrder")
        if let comparisonSelector {
            coder.encode(NSStringFromSelector(comparisonSelector), forKey: "NSSelector")
        }
    }

    /// Secure archive round trips confirm this capability (docs/spec/Foundation/NSSortDescriptor.md, U16).
    open class var supportsSecureCoding: Bool { true }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSSortDescriptor else { return false }
        return sortKey == other.sortKey && forward == other.forward
            && comparisonSelector == other.comparisonSelector && comparisonBlock === other.comparisonBlock
    }

    open override var description: String {
        let comparison: String
        if let comparisonBlock {
            comparison = "BLOCK(\(Unmanaged.passUnretained(comparisonBlock).toOpaque()))"
        } else {
            comparison = NSStringFromSelector(comparisonSelector!)
        }
        return "(\(sortKey ?? ""), \(forward ? "ascending" : "descending"), NO, \(comparison))"
    }

    open override var debugDescription: String { description }
}

extension NSSortDescriptor {
    public convenience init<Root, Value>(keyPath: KeyPath<Root, Value>, ascending: Bool) {
        self.init(key: codingKey(for: keyPath), ascending: ascending)
        swiftKeyPath = keyPath
    }

    public convenience init<Root, Value>(keyPath: KeyPath<Root, Value>, ascending: Bool, comparator cmptr: @escaping Comparator) {
        self.init(key: codingKey(for: keyPath), ascending: ascending, comparator: cmptr)
        swiftKeyPath = keyPath
    }

    public var keyPath: AnyKeyPath? { swiftKeyPath }

    @available(iOS, introduced: 15.0, deprecated: 17.0)
    public convenience init<Compared>(_ sortDescriptor: SortDescriptor<Compared>) {
        self.init(converting: sortDescriptor)
    }

    public convenience init<Compared>(_ sortDescriptor: SortDescriptor<Compared>) where Compared: NSObject {
        self.init(converting: sortDescriptor)
    }

    private convenience init<Compared>(converting descriptor: SortDescriptor<Compared>) {
        guard Compared.self is NSObject.Type, let path = descriptor.keyPath else {
            preconditionFailure("Conversion requires a SortDescriptor with a key-value coding key")
        }
        let valueType = type(of: path).valueType
        let selector = descriptor.stringComparator == nil && (valueType == String.self || valueType == String?.self)
            ? NSSelectorFromString("localizedStandardCompare:") : nil
        self.init(key: codingKey(for: path), ascending: descriptor.order == .forward, selector: selector)
    }
}

private func codingKey(for path: AnyKeyPath) -> String {
    guard let key = path._kvcKeyPathString else {
        preconditionFailure("The key path must support key-value coding")
    }
    return key
}

private func compareValues(_ lhs: Any, _ rhs: Any, using selector: Selector) -> ComparisonResult {
    let receiver = lhs as AnyObject
    let argument = rhs as AnyObject
    let name = NSStringFromSelector(selector)
    if name == "compare:" {
        if receiver is NSNumber {
            precondition(argument is NSNumber, "Numbers must be compared with numbers")
        } else if receiver is NSString {
            precondition(argument is NSString, "Strings must be compared with strings")
        } else if let date = receiver as? NSDate {
            guard let other = argument as? NSDate else {
                preconditionFailure("Dates must be compared with dates")
            }
            return date.compare(other as Date)
        } else if let uuid = receiver as? NSUUID {
            guard let other = argument as? NSUUID else {
                preconditionFailure("UUIDs must be compared with UUIDs")
            }
            return uuid.compare(other.bridgedValue)
        }
    }

    if receiver.responds(to: selector), let implementation = receiver.method(for: selector) {
        typealias Comparison = @convention(c) (AnyObject, Selector, AnyObject) -> Int
        let result = unsafeBitCast(implementation, to: Comparison.self)(receiver, selector, argument)
        guard let order = ComparisonResult(rawValue: result) else {
            preconditionFailure("Comparison selector must return a ComparisonResult")
        }
        return order
    }

    if let string = receiver as? NSString, let other = argument as? NSString {
        if name == "caseInsensitiveCompare:" {
            return string.caseInsensitiveCompare(other as String)
        }
        if name == "localizedCompare:" || name == "localizedCaseInsensitiveCompare:" || name == "localizedStandardCompare:" {
            return localizedOrder(string as String, other as String,
                                  caseInsensitive: name == "localizedCaseInsensitiveCompare:",
                                  numeric: name == "localizedStandardCompare:")
        }
    }
    preconditionFailure("Compared value does not implement \(name)")
}

@_silgen_name("_NashiSortCompareLocalized")
private func compareLocalized(_ locale: UnsafePointer<CChar>,
                              _ lhs: UnsafePointer<CChar>, _ lhsCount: Int32,
                              _ rhs: UnsafePointer<CChar>, _ rhsCount: Int32,
                              _ caseInsensitive: Bool, _ numeric: Bool) -> Int32

private func localizedOrder(_ lhs: String, _ rhs: String, caseInsensitive: Bool, numeric: Bool) -> ComparisonResult {
    let result = Locale.current.identifier.withCString { locale in
        lhs.withCString { left in
            rhs.withCString { right in
                compareLocalized(locale, left, Int32(lhs.utf8.count), right, Int32(rhs.utf8.count),
                                 caseInsensitive, numeric)
            }
        }
    }
    if result == 0, numeric {
        return (lhs as NSString).compare(rhs, options: [.numeric, .caseInsensitive, .widthInsensitive, .forcedOrdering])
    }
    return result < 0 ? .orderedAscending : result > 0 ? .orderedDescending : .orderedSame
}

private func compareByDescriptors(_ lhs: Any, _ rhs: Any, _ descriptors: [NSSortDescriptor]) -> ComparisonResult {
    for descriptor in descriptors {
        let order = descriptor.compare(lhs, to: rhs)
        if order != .orderedSame { return order }
    }
    return .orderedSame
}

extension NSArray {
    public func sortedArray(using sortDescriptors: [NSSortDescriptor]) -> [Any] {
        sortedArray(comparator: { compareByDescriptors($0, $1, sortDescriptors) })
    }
}

extension NSMutableArray {
    public func sort(using sortDescriptors: [NSSortDescriptor]) {
        guard !sortDescriptors.isEmpty, count > 1 else { return }
        sort(comparator: { compareByDescriptors($0, $1, sortDescriptors) })
    }
}

extension NSSet {
    public func sortedArray(using sortDescriptors: [NSSortDescriptor]) -> [Any] {
        allObjects.sorted { compareByDescriptors($0, $1, sortDescriptors) == .orderedAscending }
    }
}

extension NSOrderedSet {
    public func sortedArray(using sortDescriptors: [NSSortDescriptor]) -> [Any] {
        sortedArray(comparator: { compareByDescriptors($0, $1, sortDescriptors) })
    }
}

extension NSMutableOrderedSet {
    public func sort(using sortDescriptors: [NSSortDescriptor]) {
        guard !sortDescriptors.isEmpty, count > 1 else { return }
        sort(comparator: { compareByDescriptors($0, $1, sortDescriptors) })
    }
}
