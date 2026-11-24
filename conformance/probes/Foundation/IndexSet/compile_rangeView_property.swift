// SPDX-License-Identifier: Apache-2.0
// Compile probe: the rangeView property.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_rangeView_property(_ r: Recorder) {
    let f: (IndexSet) -> IndexSet.RangeView = { $0.rangeView }
    _ = f
    r.record("compiles", true)
}
