// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath._unconditionallyBridgeFromObjectiveC(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_unconditionallyBridgeFromObjectiveC(_ r: Recorder) {
    let f: (NSIndexPath?) -> IndexPath = { IndexPath._unconditionallyBridgeFromObjectiveC($0) }
    _ = f
    r.record("compiles", true)
}
