// SPDX-License-Identifier: Apache-2.0
// Compile probe: receive() exists where Input is Void and returns a demand.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_Subscriber_receive_void(_ r: Recorder) {
    func call<T: Subscriber>(_ subscriber: T) -> Subscribers.Demand where T.Input == Void {
        subscriber.receive()
    }
    r.record("compiles", true)
}
