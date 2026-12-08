// SPDX-License-Identifier: Apache-2.0
// C3: NSData() and NSMutableData() compared both ways with isEqual(_:).
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_c3_empty_equal(_ r: Recorder) {
    let a = NSData()
    let b = NSMutableData()
    r.record("data_equal_mutable", a.isEqual(b))
    r.record("mutable_equal_data", b.isEqual(a))
}
