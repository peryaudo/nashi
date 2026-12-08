// SPDX-License-Identifier: Apache-2.0
// K9: NSData(bytes:length:) assigns to a non-optional NSData.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k9_bytes_length_not_failable(_ r: Recorder) {
    let f: (UnsafeRawPointer?, Int) -> Int = { p, n in
        let d: NSData = NSData(bytes: p, length: n)
        return d.length
    }
    _ = f
    r.record("compiled", true)
}
