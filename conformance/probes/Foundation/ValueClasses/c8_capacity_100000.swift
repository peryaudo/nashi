// SPDX-License-Identifier: Apache-2.0
// C8: NSMutableData(capacity: 100000): non-nil and length.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_c8_capacity_100000(_ r: Recorder) {
    let m = NSMutableData(capacity: 100000)
    r.record("non_nil", m != nil)
    r.record("length", m?.length)
}
