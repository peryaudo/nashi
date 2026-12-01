// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m1_init_capacity_4_append_100(_ r: Recorder) {
    let m = NSMutableString(capacity: 4)
    m.append(String(repeating: "a", count: 100))
    r.record("length", m.length)
}
