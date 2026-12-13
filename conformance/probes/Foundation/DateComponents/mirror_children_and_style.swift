// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_mirror_children_and_style(_ r: Recorder) {
    let c = DateComponents(year: 2024, month: 3)
    let m = c.customMirror
    r.record("labels", m.children.map { $0.label ?? "nil" }.joined(separator: ","))
    r.record("style", m.displayStyle == .struct)
    r.record("values", m.children.map { String(describing: $0.value) }.joined(separator: ","))
}
