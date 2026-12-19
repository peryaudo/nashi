// SPDX-License-Identifier: Apache-2.0
import CoreGraphics
import Foundation
import ProbeKit

func probe_CoreGraphics_CGAffineTransform_equality_hash_1(_ r: Recorder) {
    let a = CGAffineTransform(a: 2, b: 3, c: -4, d: 5, tx: 7, ty: -11)
    let b = CGAffineTransform(a: 2, b: 3, c: -4, d: 5, tx: 7, ty: -11)
    r.record("equal", a == b)
    if a == b {
        var first = Hasher()
        var second = Hasher()
        a.hash(into: &first)
        b.hash(into: &second)
        r.record("hashesEqual", first.finalize() == second.finalize())
    }
}
