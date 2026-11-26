// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the mirror of a type-erased subscriber made of closures.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_mirror(_ r: Recorder) {
    let erased = AnySubscriber<Int, Never>(receiveValue: { _ in .none })
    let mirror = erased.customMirror
    r.record("subjectType", String(describing: mirror.subjectType))
    r.record("labels", mirror.children.map { $0.label ?? "<nil>" })
    r.record("displayStyle", mirror.displayStyle.map { String(describing: $0) } ?? "nil")
}
