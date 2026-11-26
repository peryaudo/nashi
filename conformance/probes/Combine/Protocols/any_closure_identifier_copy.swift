// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a copy of a type-erased subscriber made of closures keeps the identifier.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_identifier_copy(_ r: Recorder) {
    let a = AnySubscriber<Int, Never>(receiveValue: { _ in .none })
    let copy = a
    r.record("copyEqual", a.combineIdentifier == copy.combineIdentifier)
    r.record("stable", a.combineIdentifier == a.combineIdentifier)
}
