// SPDX-License-Identifier: Apache-2.0
// Whether two type-erased subscribers made of closures have different identifiers.
// The public set observes the same behavior with other inputs in any_closure_identifier_distinct.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_identifier_distinct_other(_ r: Recorder) {
    let make: () -> AnySubscriber<String, Never> = { AnySubscriber(receiveValue: { _ in .max(1) }) }
    let a = make()
    let b = make()
    r.record("equal", a.combineIdentifier == b.combineIdentifier)
}
