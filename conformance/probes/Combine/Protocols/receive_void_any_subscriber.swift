// SPDX-License-Identifier: Apache-2.0
// receive() on a type-erased subscriber of Void runs the value closure.
import Combine
import ProbeKit

func probe_Combine_Protocols_receive_void_any_subscriber(_ r: Recorder) {
    var calls = 0
    let subscriber = AnySubscriber<Void, Never>(receiveValue: { _ in
        calls += 1
        return .max(1)
    })
    let demand = subscriber.receive()
    r.record("calls", calls)
    r.record("max", demand.max)
    r.record("isUnlimited", demand == Subscribers.Demand.unlimited)
}
