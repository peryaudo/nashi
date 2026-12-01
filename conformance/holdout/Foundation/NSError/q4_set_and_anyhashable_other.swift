// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_q4_set_and_anyhashable_other(_ r: Recorder) {
    let a = NSError(domain: "probe.NSError.q4_set_and_anyhashable_other", code: -1, userInfo: ["k": "v"])
    let b = NSError(domain: "probe.NSError.q4_set_and_anyhashable_other", code: -1, userInfo: ["k": "v"])
    let c = NSError(domain: "probe.NSError.q4_set_and_anyhashable_other", code: 0, userInfo: ["k": "v"])
    r.record("equal_set_count", Set([a, b]).count)
    r.record("equal_anyhashable", AnyHashable(a) == AnyHashable(b))
    r.record("different_set_count", Set([a, c]).count)
    r.record("different_anyhashable", AnyHashable(a) == AnyHashable(c))
}
