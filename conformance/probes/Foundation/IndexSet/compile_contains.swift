// SPDX-License-Identifier: Apache-2.0
// Compile probe: contains(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_contains(_ r: Recorder) {
    let f: (IndexSet, IndexSet.Element) -> Bool = { $0.contains($1) }
    _ = f
    r.record("compiles", true)
}
