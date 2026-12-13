// SPDX-License-Identifier: Apache-2.0
// R10: as r10_class_from_string, with other names.
import Foundation
import ProbeKit

final class R10OtherSub: NSObject {}
@objc(NamedSubR10Other) final class NamedOtherR10: NSObject {}

private func same(_ name: String, _ c: AnyClass) -> Bool? {
    guard let found = NSClassFromString(name) else { return nil }
    return found === c
}

func probe_Foundation_NSObject_r10_class_from_string_other(_ r: Recorder) {
    r.record("nsmutablestring", same("NSMutableString", NSMutableString.self))
    r.record("nsnumber", same("NSNumber", NSNumber.self))
    r.record("sub_round_trip", same(NSStringFromClass(R10OtherSub.self), R10OtherSub.self))
    r.record("named", same("NamedSubR10Other", NamedOtherR10.self))
    r.record("trailing_space", same("NSObject ", NSObject.self))
    r.record("swift_name_of_named", same(String(reflecting: NamedOtherR10.self), NamedOtherR10.self))
}
