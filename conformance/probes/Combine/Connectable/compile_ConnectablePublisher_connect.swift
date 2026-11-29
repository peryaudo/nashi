// SPDX-License-Identifier: Apache-2.0
// Compile probe: connect() of a ConnectablePublisher takes no parameters and returns any Cancellable.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_ConnectablePublisher_connect(_ r: Recorder) {
    func call<P: ConnectablePublisher>(_ publisher: P) -> any Cancellable {
        return publisher.connect()
    }
    let method: (Publishers.MakeConnectable<Just<Int>>) -> () -> any Cancellable = Publishers.MakeConnectable<Just<Int>>.connect
    _ = method
    r.record("compiles", true)
}
