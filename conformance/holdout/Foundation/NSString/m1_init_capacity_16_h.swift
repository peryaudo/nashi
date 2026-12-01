// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSString_m1_init_capacity_16_h(_ r: Recorder) {
    let m = NSMutableString(capacity: 16)
    r.record("length", m.length)
}
