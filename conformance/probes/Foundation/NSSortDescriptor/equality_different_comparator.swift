// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSSortDescriptor_equality_different_comparator(_ r: Recorder) {
    let block: Comparator = { ($0 as! NSNumber).compare($1 as! NSNumber) }
    let first = NSSortDescriptor(key: "age", ascending: true, comparator: block)
    let second = NSSortDescriptor(key: "age", ascending: true, comparator: { ($1 as! NSNumber).compare($0 as! NSNumber) })
    r.record("equal", first.isEqual(second))
    r.record("equal_hashes_when_equal", first.isEqual(second) ? first.hash == second.hash : nil)
}
