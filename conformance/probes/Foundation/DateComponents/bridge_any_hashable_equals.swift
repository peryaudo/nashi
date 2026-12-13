// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_bridge_any_hashable_equals(_ r: Recorder) {
    let v = DateComponents(year: 2024, month: 3)
    let n = v as NSDateComponents
    r.record("equal", AnyHashable(v) == AnyHashable(n))
    r.record("hashEqual", AnyHashable(v).hashValue == AnyHashable(n).hashValue)
}
