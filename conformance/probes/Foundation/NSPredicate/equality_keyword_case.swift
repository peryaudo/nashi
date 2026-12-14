// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_equality_keyword_case(_ r: Recorder) {
    let left = NSPredicate(format: "a IN {1, 2}")
    let right = NSPredicate(format: "a in {1, 2}")
    r.record("equal", left.isEqual(right))
    r.record("sameHash", left.hash == right.hash)
}
