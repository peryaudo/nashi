// SPDX-License-Identifier: Apache-2.0
// M4: a proxy for an undefined key; the mutation is last and ends the process.
import Foundation
import ProbeKit

func probe_Foundation_KVC_m4_undefined_proxy(_ r: Recorder) {
    let o = NSObject()
    let p = o.mutableArrayValue(forKey: "nothing")
    r.record("created", true)
    r.record("count", p.count)
    p.add("x")
}
