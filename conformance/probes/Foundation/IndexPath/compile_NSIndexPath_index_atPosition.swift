// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSIndexPath.index(atPosition:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_NSIndexPath_index_atPosition(_ r: Recorder) {
    let f: (NSIndexPath, Int) -> Int = { $0.index(atPosition: $1) }
    _ = f
    r.record("compiles", true)
}
