// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath._forceBridgeFromObjectiveC(_:result:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_forceBridgeFromObjectiveC(_ r: Recorder) {
    let f: (NSIndexPath, inout IndexPath?) -> Void = { IndexPath._forceBridgeFromObjectiveC($0, result: &$1) }
    _ = f
    r.record("compiles", true)
}
