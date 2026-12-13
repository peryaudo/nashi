// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSIndexPath.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_type_NSIndexPath(_ r: Recorder) {
    let t: NSIndexPath.Type = NSIndexPath.self
    _ = t
    let o: NSObject.Type = NSIndexPath.self
    _ = o
    r.record("compiles", true)
}
