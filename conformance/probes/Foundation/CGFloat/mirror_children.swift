// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the children and display style of the mirror.
import Foundation
import ProbeKit

func probe_Foundation_CGFloat_mirror_children(_ r: Recorder) {
    let m = Mirror(reflecting: CGFloat(1.5))
    r.record("count", m.children.count)
    r.record("displayStyle", m.displayStyle.map { String(describing: $0) })
    r.record("hasSuperclassMirror", m.superclassMirror != nil)
    r.record("labels", m.children.map { $0.label })
}
