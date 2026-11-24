// SPDX-License-Identifier: Apache-2.0
// Compile probe: integerLessThanOrEqualTo(_:).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_integerLessThanOrEqualTo(_ r: Recorder) {
    let f: (IndexSet, IndexSet.Element) -> IndexSet.Element? = { $0.integerLessThanOrEqualTo($1) }
    _ = f
    r.record("compiles", true)
}
