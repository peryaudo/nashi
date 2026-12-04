// SPDX-License-Identifier: Apache-2.0
// K5: whether NSEnumerator() builds (compiled, the object made and not used).
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_k5_nsenumerator_init(_ r: Recorder) {
    let e = NSEnumerator()
    _ = e
    r.record("compiled", true)
}
