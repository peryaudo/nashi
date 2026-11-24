// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(integer:).
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_init_integer(_ r: Recorder) {
    let f: (IndexSet.Element) -> IndexSet = { IndexSet(integer: $0) }
    _ = f
    r.record("compiles", true)
}
