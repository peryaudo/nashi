// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSIndexPath.removingLastIndex().
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_NSIndexPath_removingLastIndex(_ r: Recorder) {
    let f: (NSIndexPath) -> IndexPath = { $0.removingLastIndex() }
    _ = f
    r.record("compiles", true)
}
