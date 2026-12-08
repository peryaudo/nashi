// SPDX-License-Identifier: Apache-2.0
// A CGFloat stored property seen through the mirror of the struct that holds it.
import Foundation
import ProbeKit

private struct Box {
    let width: CGFloat
}

func probe_Foundation_CGFloat_mirror_in_struct(_ r: Recorder) {
    let m = Mirror(reflecting: Box(width: 2))
    let child = m.children.first
    r.record("label", child?.label)
    r.record("valueType", child.map { String(describing: type(of: $0.value)) })
    r.record("value", child.map { String(describing: $0.value) })
}
