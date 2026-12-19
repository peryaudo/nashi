// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_equality_hash_2(_ r: Recorder) {
    let a = CGAffineTransform(scaleX: .nan, y: 2)
    let b = CGAffineTransform(scaleX: .nan, y: 2)
    r.record("equal", a == b)
    if a == b {
        var first = Hasher()
        var second = Hasher()
        a.hash(into: &first)
        b.hash(into: &second)
        r.record("hashesEqual", first.finalize() == second.finalize())
    }
}
