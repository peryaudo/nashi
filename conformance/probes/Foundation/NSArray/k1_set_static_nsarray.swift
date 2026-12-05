// SPDX-License-Identifier: Apache-2.0
// K1: an assignment through the subscript on a receiver whose static type is NSArray, built and never run.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_k1_set_static_nsarray(_ r: Recorder) {
    let set: (NSArray, Int, Any) -> Void = { a, i, x in a[i] = x }
    _ = set
    r.record("compiled", true)
}
