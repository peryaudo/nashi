// SPDX-License-Identifier: Apache-2.0
// R5: as r5_conforms, with Foundation types and a protocol that includes another.
import Foundation
import ProbeKit

@objc private protocol Base { @objc func base() }
@objc private protocol Derived: Base { @objc func derived() }
private final class Impl: NSObject, Derived {
    @objc func base() {}
    @objc func derived() {}
}

func probe_Foundation_NSObject_r5_conforms_other(_ r: Recorder) {
    r.record("impl_derived", Impl().conforms(to: Derived.self))
    r.record("impl_base", Impl().conforms(to: Base.self))
    r.record("impl_nscopying", Impl().conforms(to: NSCopying.self))
    r.record("string_nscopying", NSString().conforms(to: NSCopying.self))
    r.record("mstring_nsmutablecopying", NSMutableString().conforms(to: NSMutableCopying.self))
    r.record("string_nsmutablecopying", NSString().conforms(to: NSMutableCopying.self))
    r.record("class_nsstring_nscopying", NSString.conforms(to: NSCopying.self))
}
