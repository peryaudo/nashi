// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSIndexPath.init().
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_NSIndexPath_init(_ r: Recorder) {
    let p = NSIndexPath()
    _ = p
    r.record("compiles", true)
}
