// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_hash_into_other(_ r: Recorder) {
    let x = CGFloat(-1e-200)
    var h = Hasher()
    x.hash(into: &h)
    r.record("equal", h.finalize() == x.hashValue)
}
