// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_equality_different_direction_other(_ r: Recorder) {
    let first = NSSortDescriptor(key: "rank", ascending: true)
    let second = NSSortDescriptor(key: "rank", ascending: false)
    r.record("equal", first.isEqual(second))
    r.record("equal_hashes_when_equal", first.isEqual(second) ? first.hash == second.hash : nil)
}
