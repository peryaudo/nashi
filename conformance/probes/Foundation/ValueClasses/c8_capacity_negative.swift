// SPDX-License-Identifier: Apache-2.0
// C8: NSMutableData(capacity: -1): non-nil and length. May end the process; alone.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_c8_capacity_negative(_ r: Recorder) {
    let m = NSMutableData(capacity: -1)
    r.record("non_nil", m != nil)
    r.record("length", m?.length)
}
