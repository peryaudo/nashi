// SPDX-License-Identifier: Apache-2.0
// Setter search and unboxing in Apple's Key-Value Coding Programming Guide
// (SearchImplementation and DataTypes, linked in NumberFormatter.md).

import ObjectiveC
import Glibc
internal import NashiRuntime

extension NSObject {
    @objc(setValue:forKey:)
    open func setValue(_ value: Any?, forKey key: String) {
        guard !key.isEmpty, !key.utf8.contains(0), !key.contains(":") else {
            nashiUnimplemented("NSObject.setValue(_:forKey:)")
        }
        let suffix = key.prefix(1).uppercased() + key.dropFirst() + ":"
        for prefix in ["set", "_set"] {
            let selector = NSSelectorFromString(prefix + suffix)
            guard let method = class_getInstanceMethod(type(of: self), selector) else { continue }
            assign(value.map { $0 as AnyObject }, using: method, selector: selector)
            return
        }
        // Direct instance variable access and undefined keys belong to Foundation/KVC.
        nashiUnimplemented("NSObject.setValue(_:forKey:)")
    }

    private func assign(_ value: AnyObject?, using method: Method, selector: Selector) {
        let result = method_copyReturnType(method)
        defer { free(result) }
        guard String(cString: result) == "v", method_getNumberOfArguments(method) == 3,
              let argument = method_copyArgumentType(method, 2) else {
            nashiUnimplemented("NSObject.setValue(_:forKey:)")
        }
        defer { free(argument) }
        let implementation = method_getImplementation(method)
        let encoding = String(cString: argument)
        if encoding == "@" {
            typealias Setter = @convention(c) (AnyObject, Selector, AnyObject?) -> Void
            unsafeBitCast(implementation, to: Setter.self)(self, selector, value)
            return
        }
        guard let number = value as? NSNumber else {
            nashiUnimplemented("NSObject.setValue(_:forKey:)")
        }
        // Match the accessor's ABI, including signedness and the floating-point registers.
        switch encoding {
        case "B":
            typealias Setter = @convention(c) (AnyObject, Selector, Bool) -> Void
            unsafeBitCast(implementation, to: Setter.self)(self, selector, number.boolValue)
        case "c":
            typealias Setter = @convention(c) (AnyObject, Selector, Int8) -> Void
            unsafeBitCast(implementation, to: Setter.self)(self, selector, number.int8Value)
        case "C":
            typealias Setter = @convention(c) (AnyObject, Selector, UInt8) -> Void
            unsafeBitCast(implementation, to: Setter.self)(self, selector, number.uint8Value)
        case "s":
            typealias Setter = @convention(c) (AnyObject, Selector, Int16) -> Void
            unsafeBitCast(implementation, to: Setter.self)(self, selector, number.int16Value)
        case "S":
            typealias Setter = @convention(c) (AnyObject, Selector, UInt16) -> Void
            unsafeBitCast(implementation, to: Setter.self)(self, selector, number.uint16Value)
        case "i", "l":
            typealias Setter = @convention(c) (AnyObject, Selector, Int32) -> Void
            unsafeBitCast(implementation, to: Setter.self)(self, selector, number.int32Value)
        case "I", "L":
            typealias Setter = @convention(c) (AnyObject, Selector, UInt32) -> Void
            unsafeBitCast(implementation, to: Setter.self)(self, selector, number.uint32Value)
        case "q":
            typealias Setter = @convention(c) (AnyObject, Selector, Int64) -> Void
            unsafeBitCast(implementation, to: Setter.self)(self, selector, number.int64Value)
        case "Q":
            typealias Setter = @convention(c) (AnyObject, Selector, UInt64) -> Void
            unsafeBitCast(implementation, to: Setter.self)(self, selector, number.uint64Value)
        case "f":
            typealias Setter = @convention(c) (AnyObject, Selector, Float) -> Void
            unsafeBitCast(implementation, to: Setter.self)(self, selector, number.floatValue)
        case "d":
            typealias Setter = @convention(c) (AnyObject, Selector, Double) -> Void
            unsafeBitCast(implementation, to: Setter.self)(self, selector, number.doubleValue)
        default: nashiUnimplemented("NSObject.setValue(_:forKey:)")
        }
    }
}
