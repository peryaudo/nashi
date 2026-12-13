// SPDX-License-Identifier: Apache-2.0
// Compile probe: forced cast of an object to IndexPath.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_forceBridgeFromObjectiveC(_ r: Recorder) {
    let f: (NSIndexPath) -> IndexPath = { ($0 as AnyObject) as! IndexPath }
    _ = f
    r.record("compiles", true)
}
