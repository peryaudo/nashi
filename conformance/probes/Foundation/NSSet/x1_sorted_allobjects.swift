// SPDX-License-Identifier: Apache-2.0
// X1: NSArray(array: s.allObjects) sorted with NSString.compare(_:): the texts.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_x1_sorted_allobjects(_ r: Recorder) {
    let s = sset(["c", "a", "b"])
    let a = NSArray(array: s.allObjects).sortedArray(using: #selector(NSString.compare(_:)))
    r.record("texts", a.map { ($0 as? String) ?? "?" })
}
