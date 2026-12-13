// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSIndexPath.compare(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_NSIndexPath_compare(_ r: Recorder) {
    let f: (NSIndexPath, IndexPath) -> ComparisonResult = { $0.compare($1) }
    _ = f
    r.record("compiles", true)
}
