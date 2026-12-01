// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m1_init_capacity_4(_ r: Recorder) {
    let m = NSMutableString(capacity: 4)
    r.record("length", m.length)
}
