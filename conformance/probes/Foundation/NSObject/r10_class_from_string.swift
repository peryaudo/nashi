// SPDX-License-Identifier: Apache-2.0
// R10: NSClassFromString of names of loaded and unknown classes.
import Foundation
import ProbeKit

final class R10Sub: NSObject {}
@objc(NamedSubR10) final class NamedSub2R10: NSObject {}
struct R10Outer { final class Inner: NSObject {} }
final class R10Box<T>: NSObject {}
class R10Plain {}

private func same(_ name: String, _ c: AnyClass) -> Bool? {
    guard let found = NSClassFromString(name) else { return nil }
    return found === c
}

func probe_Foundation_NSObject_r10_class_from_string(_ r: Recorder) {
    r.record("nsobject", same("NSObject", NSObject.self))
    r.record("nsstring", same("NSString", NSString.self))
    r.record("unknown", same("NoSuchClass_Nashi", NSObject.self))
    r.record("empty", same("", NSObject.self))
    r.record("leading_space", same(" NSObject", NSObject.self))
    r.record("lowercase", same("nsobject", NSObject.self))
    r.record("sub_by_class_name", same(NSStringFromClass(R10Sub.self), R10Sub.self))
    r.record("sub_unqualified", same("R10Sub", R10Sub.self))
    r.record("named", same("NamedSubR10", NamedSub2R10.self))
    r.record("nested_round_trip", same(NSStringFromClass(R10Outer.Inner.self), R10Outer.Inner.self))
    r.record("generic_round_trip", same(NSStringFromClass(R10Box<Int>.self), R10Box<Int>.self))
    r.record("swift_string", same("Swift.String", NSObject.self))
    r.record("plain_reflecting", same(String(reflecting: R10Plain.self), R10Plain.self))
}
