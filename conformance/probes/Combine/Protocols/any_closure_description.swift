// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the text of a type-erased subscriber made of closures.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_description(_ r: Recorder) {
    let subscriber = AnySubscriber<Int, Never>(receiveValue: { _ in .none })
    r.record("description", subscriber.description)
}
