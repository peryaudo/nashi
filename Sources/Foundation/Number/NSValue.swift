// SPDX-License-Identifier: Apache-2.0
// The value class, declared from https://developer.apple.com/documentation/foundation/nsvalue and
// the pages of its members (docs/spec/Foundation/NSNumber.md). The selectors are those of the
// Objective-C side of the same pages; the four initializers that Objective-C spells as class
// methods have none because an initializer cannot carry such a selector, and the generic method
// has none because Objective-C cannot express it.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSValue)
open class NSValue: NSObject, NSCopying {
    @objc(initWithBytes:objCType:)
    public init(bytes value: UnsafeRawPointer, objCType type: UnsafePointer<CChar>) {
        nashiUnimplemented("NSValue.init(bytes:objCType:)")
    }

    public convenience init(_ value: UnsafeRawPointer, withObjCType type: UnsafePointer<CChar>) {
        nashiUnimplemented("NSValue.init(_:withObjCType:)")
    }

    public convenience init(pointer: UnsafeRawPointer?) {
        nashiUnimplemented("NSValue.init(pointer:)")
    }

    public convenience init(nonretainedObject anObject: Any?) {
        nashiUnimplemented("NSValue.init(nonretainedObject:)")
    }

    public convenience init(range: NSRange) {
        nashiUnimplemented("NSValue.init(range:)")
    }

    @objc(getValue:)
    open func getValue(_ value: UnsafeMutableRawPointer) {
        nashiUnimplemented("NSValue.getValue(_:)")
    }

    @objc(getValue:size:)
    open func getValue(_ value: UnsafeMutableRawPointer, size: Int) {
        nashiUnimplemented("NSValue.getValue(_:size:)")
    }

    @objc
    open var objCType: UnsafePointer<CChar> { nashiUnimplemented("NSValue.objCType") }

    @objc
    open var pointerValue: UnsafeMutableRawPointer? { nashiUnimplemented("NSValue.pointerValue") }

    @objc
    open var nonretainedObjectValue: Any? { nashiUnimplemented("NSValue.nonretainedObjectValue") }

    @objc
    open var rangeValue: NSRange { nashiUnimplemented("NSValue.rangeValue") }

    @objc(isEqualToValue:)
    @discardableResult
    open func isEqual(to value: NSValue) -> Bool {
        nashiUnimplemented("NSValue.isEqual(to:)")
    }

    public func value<StoredType>(of type: StoredType.Type) -> StoredType? {
        nashiUnimplemented("NSValue.value(of:)")
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSValue.copy(with:)")
    }
}
