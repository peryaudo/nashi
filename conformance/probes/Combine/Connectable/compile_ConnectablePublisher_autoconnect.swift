// SPDX-License-Identifier: Apache-2.0
// Compile probe: autoconnect() of a ConnectablePublisher takes no parameters and returns Publishers.Autoconnect<Self>.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_ConnectablePublisher_autoconnect(_ r: Recorder) {
    func call<P: ConnectablePublisher>(_ publisher: P) -> Publishers.Autoconnect<P> {
        return publisher.autoconnect()
    }
    let method: (Publishers.MakeConnectable<Just<Int>>) -> () -> Publishers.Autoconnect<Publishers.MakeConnectable<Just<Int>>> = Publishers.MakeConnectable<Just<Int>>.autoconnect
    _ = method
    r.record("compiles", true)
}
