// SPDX-License-Identifier: Apache-2.0
// K9: NSMutableData(capacity:) needs unwrapping.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k9_capacity_failable(_ r: Recorder) {
    let f: (Int) -> Int = { n in
        if let m = NSMutableData(capacity: n) { return m.length }
        return -1
    }
    _ = f
    r.record("compiled", true)
}
