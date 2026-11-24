// SPDX-License-Identifier: Apache-2.0
// Compile probe: IndexSet is a struct that can be created and copied by value.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_compile_type_IndexSet(_ r: Recorder) {
    let a = IndexSet()
    var b = a
    b.insert(1)
    let t: IndexSet.Type = IndexSet.self
    _ = (a, b, t)
    r.record("compiles", true)
}
