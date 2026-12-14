// SPDX-License-Identifier: Apache-2.0
// NSSortDescriptor and the members of NSArray, NSMutableArray, NSSet, NSOrderedSet and
// NSMutableOrderedSet that sort by an array of sort descriptors
// (docs/spec/Foundation/NSSortDescriptor.md, "Scope"). Declared from
// https://developer.apple.com/documentation/foundation/nssortdescriptor and the pages of its
// members and of the five sorting members; every body is unimplemented.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSSortDescriptor)
open class NSSortDescriptor: NSObject, NSCopying, NSSecureCoding {
    public init(key: String?, ascending: Bool) {
        nashiUnimplemented("NSSortDescriptor.init(key:ascending:)")
    }

    public init(key: String?, ascending: Bool, selector: Selector?) {
        nashiUnimplemented("NSSortDescriptor.init(key:ascending:selector:)")
    }

    public init(key: String?, ascending: Bool, comparator cmptr: @escaping Comparator) {
        nashiUnimplemented("NSSortDescriptor.init(key:ascending:comparator:)")
    }

    @objc(initWithCoder:)
    public required init?(coder: NSCoder) {
        nashiUnimplemented("NSSortDescriptor.init(coder:)")
    }

    open var key: String? {
        nashiUnimplemented("NSSortDescriptor.key")
    }

    open var ascending: Bool {
        nashiUnimplemented("NSSortDescriptor.ascending")
    }

    open var selector: Selector? {
        nashiUnimplemented("NSSortDescriptor.selector")
    }

    open var comparator: Comparator {
        nashiUnimplemented("NSSortDescriptor.comparator")
    }

    open func compare(_ object1: Any, to object2: Any) -> ComparisonResult {
        nashiUnimplemented("NSSortDescriptor.compare(_:to:)")
    }

    open var reversedSortDescriptor: Any {
        nashiUnimplemented("NSSortDescriptor.reversedSortDescriptor")
    }

    open func allowEvaluation() {
        nashiUnimplemented("NSSortDescriptor.allowEvaluation()")
    }

    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSSortDescriptor.copy(with:)")
    }

    open func encode(with coder: NSCoder) {
        nashiUnimplemented("NSSortDescriptor.encode(with:)")
    }

    open class var supportsSecureCoding: Bool {
        nashiUnimplemented("NSSortDescriptor.supportsSecureCoding")
    }
}

extension NSSortDescriptor {
    public convenience init<Root, Value>(keyPath: KeyPath<Root, Value>, ascending: Bool) {
        nashiUnimplemented("NSSortDescriptor.init(keyPath:ascending:)")
    }

    public convenience init<Root, Value>(keyPath: KeyPath<Root, Value>, ascending: Bool, comparator cmptr: @escaping Comparator) {
        nashiUnimplemented("NSSortDescriptor.init(keyPath:ascending:comparator:)")
    }

    public var keyPath: AnyKeyPath? {
        nashiUnimplemented("NSSortDescriptor.keyPath")
    }

    @available(iOS, introduced: 15.0, deprecated: 17.0)
    public convenience init<Compared>(_ sortDescriptor: SortDescriptor<Compared>) {
        nashiUnimplemented("NSSortDescriptor.init(_:)")
    }

    public convenience init<Compared>(_ sortDescriptor: SortDescriptor<Compared>) where Compared: NSObject {
        nashiUnimplemented("NSSortDescriptor.init(_:)")
    }
}

extension NSArray {
    public func sortedArray(using sortDescriptors: [NSSortDescriptor]) -> [Any] {
        nashiUnimplemented("NSArray.sortedArray(using:)")
    }
}

extension NSMutableArray {
    public func sort(using sortDescriptors: [NSSortDescriptor]) {
        nashiUnimplemented("NSMutableArray.sort(using:)")
    }
}

extension NSSet {
    public func sortedArray(using sortDescriptors: [NSSortDescriptor]) -> [Any] {
        nashiUnimplemented("NSSet.sortedArray(using:)")
    }
}

extension NSOrderedSet {
    public func sortedArray(using sortDescriptors: [NSSortDescriptor]) -> [Any] {
        nashiUnimplemented("NSOrderedSet.sortedArray(using:)")
    }
}

extension NSMutableOrderedSet {
    public func sort(using sortDescriptors: [NSSortDescriptor]) {
        nashiUnimplemented("NSMutableOrderedSet.sort(using:)")
    }
}
