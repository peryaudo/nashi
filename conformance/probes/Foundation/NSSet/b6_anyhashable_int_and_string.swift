// SPDX-License-Identifier: Apache-2.0
// B6: Set<AnyHashable> with 1 and the string 1 bridged: the NSSet's count.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_b6_anyhashable_int_and_string(_ r: Recorder) {
    let v: Set<AnyHashable> = [1, "1"]
    r.record("swift_count", v.count)
    r.record("count", (v as NSSet).count)
}
