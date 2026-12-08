// SPDX-License-Identifier: Apache-2.0
// K9: NSData(data:) assigns to a non-optional NSData.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k9_data_not_failable(_ r: Recorder) {
    let f: (Data) -> Int = { v in
        let d: NSData = NSData(data: v)
        return d.length
    }
    _ = f
    r.record("compiled", true)
}
