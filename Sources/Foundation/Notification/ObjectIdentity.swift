// SPDX-License-Identifier: Apache-2.0
// Whether two objects are one object for a notification center, for the equality of notifications
// (docs/spec/Foundation/NotificationCenter.md, D13) and for the references of a binary property list
// (docs/spec/Foundation/PropertyList.md): by identity, except that the numbers, strings and dates
// iOS holds in a tagged pointer compare as values. Which those are is in
// ThirdParty/llvm-project/Sources/Foundation/TaggedPointerBounds.swift. The payload of 60 bits is
// cited from runtime/objc-internal.h of apple-oss-distributions/objc4 (ThirdParty/objc4).

import ObjectiveC

/// The value of an object that iOS holds in the pointer itself, or nil for an allocated object.
internal enum PointerHeldValue: Hashable {
    case integer(encoding: CChar, value: Int64)
    case text([UInt8])
    case date(bits: UInt64)

    private static let payloadBits = 60

    init?(_ object: AnyObject) {
        if let number = object as? NSNumber {
            let encoding = number.objCType.pointee
            guard !number.isBoolean, TaggedPointerBounds.holdIntegers(encodedAs: encoding),
                  TaggedPointerBounds.hold(number.int64Value, payloadBits: PointerHeldValue.payloadBits) else {
                return nil
            }
            self = .integer(encoding: encoding, value: number.int64Value)
        } else if PointerHeldValue.isImmutableString(object), let string = object as? String {
            let text = Array(string.utf8)
            guard TaggedPointerBounds.hold(text) else {
                return nil
            }
            self = .text(text)
        } else if type(of: object) == NSDate.self, let date = object as? NSDate {
            guard TaggedPointerBounds.hold(date: date.timeIntervalSinceReferenceDate) else {
                return nil
            }
            self = .date(bits: date.timeIntervalSinceReferenceDate.bitPattern)
        } else {
            return nil
        }
    }

    /// A mutable string is an allocated object whatever it holds.
    fileprivate static func isImmutableString(_ object: AnyObject) -> Bool {
        guard let mutable = objc_lookUpClass("NSMutableString") else {
            return true
        }
        return !object.isKind(of: mutable)
    }
}

/// P7, P16: repeated bridges of a long literal can wrap the same UTF-8 storage
/// in distinct objects on this target. Compare the live buffers, never their text.
internal func sharesStringStorage(_ left: AnyObject, _ right: AnyObject) -> Bool {
    guard left is NSString, PointerHeldValue.isImmutableString(left),
          let string = left as? String else { return false }
    return sharesStringStorage(string, right)
}

internal func sharesStringStorage(_ string: String, _ right: AnyObject) -> Bool {
    guard right is NSString, PointerHeldValue.isImmutableString(right),
          var b = right as? String else { return false }
    var a = string
    return a.withUTF8 { first in
        b.withUTF8 { second in
            first.count == second.count && first.baseAddress == second.baseAddress
        }
    }
}

/// Whether the two are one sender, including values that iOS holds in the pointer.
internal func isSameObject(_ left: AnyObject, _ right: AnyObject) -> Bool {
    if left === right { return true }
    if let value = PointerHeldValue(left) {
        return value == PointerHeldValue(right)
    }
    return sharesStringStorage(left, right)
}

/// The same for two objects of which either may be missing.
internal func isSameObject(_ left: AnyObject?, _ right: AnyObject?) -> Bool {
    switch (left, right) {
    case (nil, nil): return true
    case (let left?, let right?): return isSameObject(left, right)
    default: return false
    }
}

/// Whether two names are equal as two strings are as objects: code unit by code unit.
internal func isSameName(_ left: String, _ right: String) -> Bool {
    left.utf16.elementsEqual(right.utf16)
}
