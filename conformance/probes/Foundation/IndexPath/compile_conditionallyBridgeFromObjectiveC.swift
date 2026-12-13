// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath._conditionallyBridgeFromObjectiveC(_:result:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_conditionallyBridgeFromObjectiveC(_ r: Recorder) {
    let f: (NSIndexPath, inout IndexPath?) -> Bool = { IndexPath._conditionallyBridgeFromObjectiveC($0, result: &$1) }
    _ = f
    r.record("compiles", true)
}
