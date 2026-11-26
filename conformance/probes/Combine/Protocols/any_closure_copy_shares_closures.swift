// SPDX-License-Identifier: Apache-2.0
// A copy of a type-erased subscriber made of closures runs the same closures.
import Combine
import ProbeKit

func probe_Combine_Protocols_any_closure_copy_shares_closures(_ r: Recorder) {
    var values: [Int] = []
    let subscriber = AnySubscriber<Int, Never>(receiveValue: { value in
        values.append(value)
        return .none
    })
    let copy = subscriber
    _ = subscriber.receive(1)
    _ = copy.receive(2)
    r.record("values", values)
}
