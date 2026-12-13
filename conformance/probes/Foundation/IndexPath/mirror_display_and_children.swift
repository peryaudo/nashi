// SPDX-License-Identifier: Apache-2.0
// Mirror of a path.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_mirror_display_and_children(_ r: Recorder) {
    let p: IndexPath = [1, 2, 3]
    let m = Mirror(reflecting: p)
    r.record("style", String(describing: m.displayStyle))
    r.record("count", m.children.count)
    r.record("labels", m.children.map { $0.label ?? "nil" })
    r.record("values", m.children.map { String(describing: $0.value) })
}
