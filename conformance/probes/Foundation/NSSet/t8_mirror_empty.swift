// SPDX-License-Identifier: Apache-2.0
// T8: customMirror of NSSet(): display style, number of children, and the children's values.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_t8_mirror_empty(_ r: Recorder) {
    let s = NSSet()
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
