// SPDX-License-Identifier: Apache-2.0
// U41: the dynamic type made by the class initializer by offset on a subclass.
import Foundation
import ProbeKit

private class OffsetZone: NSTimeZone, @unchecked Sendable {}

// Not inlined, so the type is read from the object rather than from its static type.
@inline(never)
private func dynamicType(_ object: AnyObject) -> AnyObject.Type {
    type(of: object)
}

func probe_Foundation_TimeZone_nstz_seconds_subclass_type(_ r: Recorder) {
    let made = dynamicType(OffsetZone(forSecondsFromGMT: 3600))
    r.record("isSubclass", made == OffsetZone.self)
    r.record("isNSTimeZone", made == NSTimeZone.self)
    r.record("isKindOfSubclass", made is OffsetZone.Type)
    r.record("matchesBaseResult", made == dynamicType(NSTimeZone(forSecondsFromGMT: 3600)))
}
