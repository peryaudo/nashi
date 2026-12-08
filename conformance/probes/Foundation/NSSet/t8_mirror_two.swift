// SPDX-License-Identifier: Apache-2.0
// T8: customMirror of sset(["a", "b"]): display style, number of children, and the children's values.
import Foundation
import ProbeKit

/// An NSSet made with init(array:) from NSString members.
private func sset(_ a: [String]) -> NSSet { NSSet(array: a.map { NSString(string: $0) }) }

func probe_Foundation_NSSet_t8_mirror_two(_ r: Recorder) {
    let s = sset(["a", "b"])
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
