// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private class ShiftedZone: NSTimeZone, @unchecked Sendable {}

// Not inlined, so the type is read from the object rather than from its static type.
@inline(never)
private func dynamicType(_ object: AnyObject) -> AnyObject.Type {
    type(of: object)
}

func probe_Foundation_TimeZone_alt_class_offset_subclass(_ r: Recorder) {
    let made = dynamicType(ShiftedZone(forSecondsFromGMT: -12600))
    r.record("isSubclass", made == ShiftedZone.self)
    r.record("isNSTimeZone", made == NSTimeZone.self)
    r.record("isKindOfSubclass", made is ShiftedZone.Type)
    r.record("matchesBaseResult", made == dynamicType(NSTimeZone(forSecondsFromGMT: -12600)))
}
