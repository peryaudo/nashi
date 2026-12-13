// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSIndexPath.length.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_NSIndexPath_length(_ r: Recorder) {
    let f: (NSIndexPath) -> Int = { $0.length }
    _ = f
    r.record("compiles", true)
}
