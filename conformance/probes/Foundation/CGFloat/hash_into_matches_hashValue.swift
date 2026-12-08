// SPDX-License-Identifier: Apache-2.0
// hash(into:) feeding a fresh Hasher against hashValue.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_hash_into_matches_hashValue(_ r: Recorder) {
    let x = CGFloat(2.75)
    var h = Hasher()
    x.hash(into: &h)
    r.record("equal", h.finalize() == x.hashValue)
}
