// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_equality_different_selector(_ r: Recorder) {
    let first = NSSortDescriptor(key: "age", ascending: true)
    let second = NSSortDescriptor(key: "age", ascending: true, selector: NSSelectorFromString("caseInsensitiveCompare:"))
    r.record("equal", first.isEqual(second))
    r.record("equal_hashes_when_equal", first.isEqual(second) ? first.hash == second.hash : nil)
}
