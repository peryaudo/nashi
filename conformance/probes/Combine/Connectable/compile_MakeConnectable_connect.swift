// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.MakeConnectable is a ConnectablePublisher and its connect() returns any Cancellable.
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_MakeConnectable_connect(_ r: Recorder) {
    func connectable<P: ConnectablePublisher>(_: P.Type) where P.Output == Int, P.Failure == Never {}
    connectable(Publishers.MakeConnectable<Just<Int>>.self)
    let method: (Publishers.MakeConnectable<Just<Int>>) -> () -> any Cancellable = Publishers.MakeConnectable<Just<Int>>.connect
    _ = method
    r.record("compiles", true)
}
