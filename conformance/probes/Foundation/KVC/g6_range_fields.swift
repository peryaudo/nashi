// SPDX-License-Identifier: Apache-2.0
// G6: value(forKey:) of an NSRange property carries its location and length.
import Foundation
import ProbeKit

private final class RangeHolder: NSObject {
    @objc var r: NSRange = NSRange(location: 1, length: 3)
}

func probe_Foundation_KVC_g6_range_fields(_ r: Recorder) {
    let o = RangeHolder()
    let v = o.value(forKey: "r") as? NSValue
    r.record("is_value", v != nil)
    r.record("location", v?.rangeValue.location ?? -1)
    r.record("length", v?.rangeValue.length ?? -1)
    r.record("obj_c_type", v.map { String(cString: $0.objCType) } ?? "")
}
