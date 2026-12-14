// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_equality_block_copy(_ r: Recorder) {
    let left = NSPredicate { _, _ in true }
    let right = left.copy() as! NSPredicate
    r.record("equal", left.isEqual(right))
    r.record("sameHash", left.hash == right.hash)
}
