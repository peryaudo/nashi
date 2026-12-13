// SPDX-License-Identifier: Apache-2.0
// R9: NSStringFromClass of several kinds of classes.
import Foundation
import ProbeKit

private func moduleName() -> String { String(String(reflecting: R9Sub.self).split(separator: ".").first ?? "") }
final class R9Sub: NSObject {}
@objc(NamedSubR9) final class NamedSub2R9: NSObject {}
struct R9Outer { final class Inner: NSObject {} }
final class R9Box<T>: NSObject {}

func probe_Foundation_NSObject_r9_class_names(_ r: Recorder) {
    r.record("nsobject", NSStringFromClass(NSObject.self))
    r.record("sub_is_reflecting", NSStringFromClass(R9Sub.self) == String(reflecting: R9Sub.self))
    r.record("sub_has_module", NSStringFromClass(R9Sub.self).contains(moduleName()))
    r.record("sub_ends_with_name", NSStringFromClass(R9Sub.self).hasSuffix("R9Sub"))
    r.record("sub_mangled_prefix", NSStringFromClass(R9Sub.self).hasPrefix("_Tt"))
    r.record("named", NSStringFromClass(NamedSub2R9.self))
    r.record("nested_is_reflecting", NSStringFromClass(R9Outer.Inner.self) == String(reflecting: R9Outer.Inner.self))
    r.record("nested_mangled_prefix", NSStringFromClass(R9Outer.Inner.self).hasPrefix("_Tt"))
    r.record("generic_is_reflecting", NSStringFromClass(R9Box<Int>.self) == String(reflecting: R9Box<Int>.self))
    r.record("generic_mangled_prefix", NSStringFromClass(R9Box<Int>.self).hasPrefix("_Tt"))
    r.record("nsstring", NSStringFromClass(NSString.self))
    r.record("nsmutablestring", NSStringFromClass(NSMutableString.self))
    r.record("literal_concrete_is_nsstring", NSStringFromClass(type(of: "x" as NSString)) == "NSString")
}
