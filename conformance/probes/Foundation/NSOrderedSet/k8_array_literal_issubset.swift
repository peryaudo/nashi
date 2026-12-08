// SPDX-License-Identifier: Apache-2.0
// K: whether an array literal passes to isSubset(of:) (two overloads take a literal).
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_k8_array_literal_issubset(_ r: Recorder) {
    let f: () -> Void = {
        let s = NSOrderedSet()
        _ = s.isSubset(of: ["a"])
    }
    _ = f
    r.record("compiled", true)
}
