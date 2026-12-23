// SPDX-License-Identifier: Apache-2.0
// A geometry value that becomes an object is an NSValue holding its bytes, as key-value coding
// states for the three types
// (https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CoreAnimation_guide/Key-ValueCodingExtensions/Key-ValueCodingExtensions.html).

import CoreGraphics
import ObjectiveC

private func box<T: BitwiseCopyable>(_ value: T, _ encoding: String) -> NSValue {
    withUnsafeBytes(of: value) { NSValue(bytes: $0.baseAddress!, objCType: encoding) }
}

private func unbox<T: BitwiseCopyable>(_ value: NSValue, _ encoding: String, into item: T) -> T? {
    guard String(cString: value.objCType) == encoding else { return nil }
    var item = item
    withUnsafeMutableBytes(of: &item) { value.getValue($0.baseAddress!, size: $0.count) }
    return item
}

private let pointEncoding = "{CGPoint=dd}"
private let sizeEncoding = "{CGSize=dd}"
private let rectEncoding = "{CGRect={CGPoint=dd}{CGSize=dd}}"

extension CGPoint: @retroactive _ObjectiveCBridgeable {
    public func _bridgeToObjectiveC() -> NSValue { box(self, pointEncoding) }
    public static func _forceBridgeFromObjectiveC(_ source: NSValue, result: inout CGPoint?) {
        result = _unconditionallyBridgeFromObjectiveC(source)
    }
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSValue, result: inout CGPoint?) -> Bool {
        result = unbox(source, pointEncoding, into: CGPoint.zero)
        return result != nil
    }
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSValue?) -> CGPoint {
        guard let item = source.flatMap({ unbox($0, pointEncoding, into: CGPoint.zero) }) else {
            fatalError("CGPoint: the object must be an NSValue holding a CGPoint")
        }
        return item
    }
}

extension CGSize: @retroactive _ObjectiveCBridgeable {
    public func _bridgeToObjectiveC() -> NSValue { box(self, sizeEncoding) }
    public static func _forceBridgeFromObjectiveC(_ source: NSValue, result: inout CGSize?) {
        result = _unconditionallyBridgeFromObjectiveC(source)
    }
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSValue, result: inout CGSize?) -> Bool {
        result = unbox(source, sizeEncoding, into: CGSize.zero)
        return result != nil
    }
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSValue?) -> CGSize {
        guard let item = source.flatMap({ unbox($0, sizeEncoding, into: CGSize.zero) }) else {
            fatalError("CGSize: the object must be an NSValue holding a CGSize")
        }
        return item
    }
}

extension CGRect: @retroactive _ObjectiveCBridgeable {
    public func _bridgeToObjectiveC() -> NSValue { box(self, rectEncoding) }
    public static func _forceBridgeFromObjectiveC(_ source: NSValue, result: inout CGRect?) {
        result = _unconditionallyBridgeFromObjectiveC(source)
    }
    public static func _conditionallyBridgeFromObjectiveC(_ source: NSValue, result: inout CGRect?) -> Bool {
        result = unbox(source, rectEncoding, into: CGRect.zero)
        return result != nil
    }
    public static func _unconditionallyBridgeFromObjectiveC(_ source: NSValue?) -> CGRect {
        guard let item = source.flatMap({ unbox($0, rectEncoding, into: CGRect.zero) }) else {
            fatalError("CGRect: the object must be an NSValue holding a CGRect")
        }
        return item
    }
}
