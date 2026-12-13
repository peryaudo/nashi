// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath._bridgeToObjectiveC().
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_bridgeToObjectiveC(_ r: Recorder) {
    let f: (IndexPath) -> NSIndexPath = { $0._bridgeToObjectiveC() }
    _ = f
    r.record("compiles", true)
}
