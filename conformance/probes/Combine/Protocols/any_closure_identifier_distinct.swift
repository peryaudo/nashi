// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether two type-erased subscribers made of closures have different identifiers.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_identifier_distinct(_ r: Recorder) {
    let a = AnySubscriber<Int, Never>()
    let b = AnySubscriber<Int, Never>()
    r.record("equal", a.combineIdentifier == b.combineIdentifier)
}
