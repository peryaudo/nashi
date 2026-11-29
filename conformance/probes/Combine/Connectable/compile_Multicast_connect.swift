// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Multicast is a ConnectablePublisher and its connect() returns any Cancellable.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_Multicast_connect(_ r: Recorder) {
    func connectable<P: ConnectablePublisher>(_: P.Type) where P.Output == Int, P.Failure == Never {}
    connectable(Publishers.Multicast<Just<Int>, PassthroughSubject<Int, Never>>.self)
    let method: (Publishers.Multicast<Just<Int>, PassthroughSubject<Int, Never>>) -> () -> any Cancellable = Publishers.Multicast<Just<Int>, PassthroughSubject<Int, Never>>.connect
    _ = method
    r.record("compiles", true)
}
