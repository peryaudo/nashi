// SPDX-License-Identifier: Apache-2.0
// B6: Set<AnyHashable> of AnyHashable(2) and AnyHashable(2.0): its count and that of the NSSet.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_b6_anyhashable_int_and_double_other(_ r: Recorder) {
    let v: Set<AnyHashable> = [AnyHashable(2), AnyHashable(2.0)]
    r.record("swift_count", v.count)
    r.record("count", (v as NSSet).count)
}
