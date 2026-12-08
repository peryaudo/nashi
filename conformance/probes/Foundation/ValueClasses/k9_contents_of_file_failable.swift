// SPDX-License-Identifier: Apache-2.0
// K9: NSData(contentsOfFile:) needs unwrapping.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_k9_contents_of_file_failable(_ r: Recorder) {
    let f: (String) -> Int = { p in
        if let d = NSData(contentsOfFile: p) { return d.length }
        return -1
    }
    _ = f
    r.record("compiled", true)
}
