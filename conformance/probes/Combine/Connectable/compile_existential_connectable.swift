// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether any ConnectablePublisher<Int, Never> can hold a Publishers.MakeConnectable and a Publishers.Multicast in turn and connect() be called through it (memo item K3).
import Combine
import ProbeKit

func probe_Combine_Connectable_compile_existential_connectable(_ r: Recorder) {
    func use() {
        var held: any ConnectablePublisher<Int, Never> = Just(1).makeConnectable()
        let first = held.connect()
        held = Just(1).multicast { PassthroughSubject<Int, Never>() }
        let second = held.connect()
        _ = (first, second)
    }
    _ = use
    r.record("compiles", true)
}
