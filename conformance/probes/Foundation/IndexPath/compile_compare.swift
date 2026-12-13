// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.compare(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_compare(_ r: Recorder) {
    let f: (IndexPath, IndexPath) -> ComparisonResult = { $0.compare($1) }
    _ = f
    r.record("compiles", true)
}
