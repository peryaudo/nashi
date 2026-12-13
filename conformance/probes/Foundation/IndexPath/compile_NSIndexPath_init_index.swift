// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSIndexPath.init(index:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_NSIndexPath_init_index(_ r: Recorder) {
    let p = NSIndexPath(index: 1)
    _ = p
    r.record("compiles", true)
}
