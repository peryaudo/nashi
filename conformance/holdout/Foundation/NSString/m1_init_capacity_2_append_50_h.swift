// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m1_init_capacity_2_append_50_h(_ r: Recorder) {
    let m = NSMutableString(capacity: 2)
    m.append(String(repeating: "b", count: 50))
    r.record("length", m.length)
}
