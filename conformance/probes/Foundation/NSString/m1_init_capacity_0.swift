// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m1_init_capacity_0(_ r: Recorder) {
    let m = NSMutableString(capacity: 0)
    r.record("length", m.length)
}
