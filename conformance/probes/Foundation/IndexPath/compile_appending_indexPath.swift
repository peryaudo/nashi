// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexPath.appending(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_compile_appending_indexPath(_ r: Recorder) {
    let f: (IndexPath, IndexPath) -> IndexPath = { $0.appending($1) }
    _ = f
    r.record("compiles", true)
}
