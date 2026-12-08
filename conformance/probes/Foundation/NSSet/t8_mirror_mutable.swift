// SPDX-License-Identifier: Apache-2.0
// T8: customMirror of mset(["a", "b"]): display style, number of children, and the children's values.
import Foundation
import ProbeKit

/// An NSMutableSet made with init() to which NSString members are added one by one.
private func mset(_ a: [String]) -> NSMutableSet {
    let m = NSMutableSet()
    for s in a { m.add(NSString(string: s)) }
    return m
}

func probe_Foundation_NSSet_t8_mirror_mutable(_ r: Recorder) {
    let s = mset(["a", "b"])
    let m = s.customMirror
    switch m.displayStyle {
    case .none: r.record("display_style", "nil")
    case .some(.set): r.record("display_style", "set")
    case .some(.class): r.record("display_style", "class")
    case .some(.collection): r.record("display_style", "collection")
    case .some(let other): r.record("display_style", "other:" + String(describing: other))
    }
    r.record("children", m.children.count)
    r.record("values", m.children.compactMap { $0.value as? String }.sorted())
}
