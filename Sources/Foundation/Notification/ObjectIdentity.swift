// SPDX-License-Identifier: Apache-2.0
// Whether two objects are one object for a notification center and for the equality of
// notifications (docs/spec/Foundation/NotificationCenter.md, D13): by identity, except that the
// numbers and strings iOS holds in a tagged pointer compare as values. The bounds of those are
// adapted from swiftlang/llvm-project at swift-6.4.3-RELEASE: the string lengths and the
// alphabet from lldb/source/Plugins/Language/ObjC/NSString.cpp, the integer widths and the
// four width bits from lldb/source/Plugins/Language/ObjC/Cocoa.cpp. The payload of 60 bits is
// cited from runtime/objc-internal.h of apple-oss-distributions/objc4 (ThirdParty/objc4).

import ObjectiveC

/// The value of an object that iOS holds in the pointer itself, or nil for an allocated object.
internal enum PointerHeldValue: Equatable {
    case integer(encoding: CChar, value: Int64)
    case text([UInt8])

    private static let valueBits = 60 - 4
    private static let alphabet = Array("eilotrm.apdnsIc ufkMShjTRxgC4013bDNvwyUL2O856P-B79AFKEWV_zGJ/HYX".utf8)

    init?(_ object: AnyObject) {
        if let number = object as? NSNumber {
            let encoding = number.objCType.pointee
            let bound = Int64(1) << (PointerHeldValue.valueBits - 1)
            guard !number.isBoolean, "csilq".utf8.contains(UInt8(bitPattern: encoding)),
                  number.int64Value >= -bound, number.int64Value < bound else {
                return nil
            }
            self = .integer(encoding: encoding, value: number.int64Value)
        } else if PointerHeldValue.isImmutableString(object), let string = object as? String {
            let text = Array(string.utf8)
            let alphabet = PointerHeldValue.alphabet
            guard text.allSatisfy({ $0 != 0 && $0 < 0x80 }),
                  text.count <= 7
                    || (text.count <= 9 && text.allSatisfy(alphabet.contains))
                    || (text.count <= 11 && text.allSatisfy(alphabet[..<32].contains)) else {
                return nil
            }
            self = .text(text)
        } else {
            return nil
        }
    }

    /// A mutable string is an allocated object whatever it holds.
    private static func isImmutableString(_ object: AnyObject) -> Bool {
        guard let mutable = objc_lookUpClass("NSMutableString") else {
            return true
        }
        return !object.isKind(of: mutable)
    }
}

/// Whether the two are the same object, or objects of one value that iOS holds in the pointer.
internal func isSameObject(_ left: AnyObject, _ right: AnyObject) -> Bool {
    if left === right {
        return true
    }
    guard let value = PointerHeldValue(left) else {
        return false
    }
    return value == PointerHeldValue(right)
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
