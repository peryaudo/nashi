// SPDX-License-Identifier: Apache-2.0
// K9: NSMutableData(length:) needs unwrapping.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k9_length_failable(_ r: Recorder) {
    let f: (Int) -> Int = { n in
        if let m = NSMutableData(length: n) { return m.length }
        return -1
    }
    _ = f
    r.record("compiled", true)
}
